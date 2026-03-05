import Foundation
import Observation

@MainActor
@Observable
final class ProfileSetupViewModel {
    private let profileService: ProfileServicing
    private let sessionStore: SessionStore

    var name = ""
    var grade = ""
    var school = ""
    var isSaving = false
    var errorMessage: String?

    init(profileService: ProfileServicing, sessionStore: SessionStore) {
        self.profileService = profileService
        self.sessionStore = sessionStore
    }

    func submit() async {
        errorMessage = nil

        guard let userID = sessionStore.currentUserID else {
            errorMessage = "Your session expired. Please sign in again."
            return
        }

        guard Validators.isNonEmpty(name), Validators.isNonEmpty(grade), Validators.isNonEmpty(school) else {
            errorMessage = "Name, grade, and school are required."
            return
        }

        isSaving = true
        defer { isSaving = false }

        do {
            try await profileService.upsertProfile(id: userID, name: name, grade: grade, school: school)

            let profile = try await profileService.fetchProfile(id: userID) ?? Profile(
                id: userID,
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                grade: grade.trimmingCharacters(in: .whitespacesAndNewlines),
                school: school.trimmingCharacters(in: .whitespacesAndNewlines),
                avatarURL: nil,
                createdAt: nil
            )

            sessionStore.finishProfile(profile)
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }
}
