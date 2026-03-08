import XCTest
@testable import Nexus

@MainActor
final class AuthViewModelTests: XCTestCase {
    func testRejectsInvalidEmail() async {
        let auth = MockAuthService()
        let profile = MockProfileService()
        let session = SessionStore(authService: auth, profileService: profile)
        let vm = AuthViewModel(authService: auth, sessionStore: session)

        vm.email = "bad-email"
        vm.password = "password123"

        await vm.submit()
        XCTAssertEqual(vm.errorMessage, "Enter a valid email address.")
    }

    func testSignUpVerificationMessage() async {
        var auth = MockAuthService()
        auth.signUpOutcome = SignUpOutcome(requiresEmailVerification: true)

        let profile = MockProfileService()
        let session = SessionStore(authService: auth, profileService: profile)
        let vm = AuthViewModel(authService: auth, sessionStore: session)

        vm.mode = .signUp
        vm.email = "student@example.com"
        vm.password = "password123"

        await vm.submit()

        XCTAssertEqual(vm.mode, .signIn)
        XCTAssertNotNil(vm.infoMessage)
    }
}

private struct MockAuthService: AuthServicing {
    var signUpOutcome = SignUpOutcome(requiresEmailVerification: false)

    func signUp(email: String, password: String) async throws -> SignUpOutcome {
        signUpOutcome
    }

    func signIn(email: String, password: String) async throws {}

    func signOut() async throws {}

    func currentUserID() -> UUID? { nil }
}

private struct MockProfileService: ProfileServicing {
    func fetchProfile(id: UUID) async throws -> Profile? { nil }
    func fetchProfiles(ids: [UUID]) async throws -> [Profile] { [] }
    func upsertProfile(id: UUID, name: String, grade: String, school: String) async throws {}
    func searchProfiles(query: String, school: String, excluding userID: UUID) async throws -> [Profile] { [] }
}
