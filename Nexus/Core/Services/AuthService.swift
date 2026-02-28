import Foundation
import Supabase

struct SignUpOutcome {
    let requiresEmailVerification: Bool
}

protocol AuthServicing: Sendable {
    func signUp(email: String, password: String) async throws -> SignUpOutcome
    func signIn(email: String, password: String) async throws
    func signOut() async throws
    func currentUserID() -> UUID?
}

struct AuthService: AuthServicing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func signUp(email: String, password: String) async throws -> SignUpOutcome {
        let response = try await client.auth.signUp(email: email, password: password)
        return SignUpOutcome(requiresEmailVerification: response.session == nil)
    }

    func signIn(email: String, password: String) async throws {
        _ = try await client.auth.signIn(email: email, password: password)
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    func currentUserID() -> UUID? {
        client.auth.currentUser?.id
    }
}
