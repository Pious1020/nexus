import XCTest
@testable import Nexus

final class ProfileServiceTests: XCTestCase {
    func testProfileDecodesSnakeCase() throws {
        let json = #"{"id":"00000000-0000-0000-0000-000000000001","name":"Ari","grade":"11","school":"Northfield","avatar_url":"https://example.com/a.png","created_at":"2026-03-08T18:00:00Z"}"#.data(using: .utf8)!
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let profile = try decoder.decode(Profile.self, from: json)
        XCTAssertEqual(profile.name, "Ari")
        XCTAssertEqual(profile.avatarURL, "https://example.com/a.png")
    }
}
