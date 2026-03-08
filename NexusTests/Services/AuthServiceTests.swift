import XCTest
@testable import Nexus

final class AuthServiceTests: XCTestCase {
    func testErrorMapperInvalidCredentials() {
        struct StubError: Error, CustomStringConvertible {
            var description: String { "invalid login credentials" }
        }

        let message = SupabaseErrorMapper.message(for: StubError())
        XCTAssertEqual(message, "Invalid email or password.")
    }

    func testErrorMapperEmailNotConfirmed() {
        struct StubError: Error, CustomStringConvertible {
            var description: String { "Email not confirmed" }
        }

        let message = SupabaseErrorMapper.message(for: StubError())
        XCTAssertEqual(message, "Please verify your email address before continuing.")
    }
}
