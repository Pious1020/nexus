import Foundation
import Observation

@MainActor
@Observable
final class SessionStore {
    enum BootstrapState {
        case loading
        case signedOut
        case needsProfile
        case ready
    }

    private let authService: AuthServicing
    private let profileService: ProfileServicing

    var bootstrapState: BootstrapState = .loading
    var currentUserID: UUID?
    var currentProfile: Profile?
    var errorMessage: String?
    var isDemoMode = false

    init(authService: AuthServicing, profileService: ProfileServicing) {
        self.authService = authService
        self.profileService = profileService
    }

    func bootstrap() async {
        bootstrapState = .loading
        errorMessage = nil
        isDemoMode = false

        guard let userID = authService.currentUserID() else {
            currentUserID = nil
            currentProfile = nil
            bootstrapState = .signedOut
            return
        }

        currentUserID = userID

        do {
            let profile = try await profileService.fetchProfile(id: userID)
            currentProfile = profile
            bootstrapState = profile == nil ? .needsProfile : .ready
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
            bootstrapState = .needsProfile
        }
    }

    func signOut() async {
        if isDemoMode {
            isDemoMode = false
            currentUserID = nil
            currentProfile = nil
            bootstrapState = .signedOut
            return
        }

        do {
            try await authService.signOut()
            isDemoMode = false
            currentUserID = nil
            currentProfile = nil
            bootstrapState = .signedOut
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }

    func finishProfile(_ profile: Profile) {
        isDemoMode = false
        currentProfile = profile
        bootstrapState = .ready
    }

    func enterDemoMode() {
        let demoID = UUID(uuidString: "11111111-1111-1111-1111-111111111111") ?? UUID()
        let demoProfile = Profile(
            id: demoID,
            name: "Nexus Student",
            grade: "11",
            school: "Northfield High",
            avatarURL: nil,
            createdAt: Date()
        )

        isDemoMode = true
        errorMessage = nil
        currentUserID = demoID
        currentProfile = demoProfile
        bootstrapState = .ready
    }
}
