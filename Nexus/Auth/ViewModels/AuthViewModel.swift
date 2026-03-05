import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel {
    enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign In"
        case signUp = "Sign Up"

        var id: String { rawValue }
    }

    private let authService: AuthServicing
    private let sessionStore: SessionStore

    var mode: Mode = .signIn
    var email = ""
    var password = ""
    var isLoading = false
    var errorMessage: String?
    var infoMessage: String?

    init(authService: AuthServicing, sessionStore: SessionStore) {
        self.authService = authService
        self.sessionStore = sessionStore
    }

    func bypassSignIn() {
        errorMessage = nil
        infoMessage = "Running in UI demo mode."
        sessionStore.enterDemoMode()
    }

    func submit() async {
        errorMessage = nil
        infoMessage = nil

        guard Validators.isValidEmail(email) else {
            errorMessage = "Enter a valid email address."
            return
        }

        guard Validators.isStrongEnoughPassword(password) else {
            errorMessage = "Password must be at least 8 characters."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            switch mode {
            case .signIn:
                try await authService.signIn(email: email, password: password)
                await sessionStore.bootstrap()
            case .signUp:
                let outcome = try await authService.signUp(email: email, password: password)

                if outcome.requiresEmailVerification {
                    infoMessage = "Check your email and confirm your account before signing in."
                    mode = .signIn
                    password = ""
                } else {
                    await sessionStore.bootstrap()
                }
            }
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }
}
