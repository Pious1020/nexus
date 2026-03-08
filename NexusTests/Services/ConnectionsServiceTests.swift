import XCTest
@testable import Nexus

final class ConnectionsServiceTests: XCTestCase {
    func testConnectionOtherUserID() {
        let me = UUID()
        let other = UUID()

        let connection = Connection(
            id: UUID(),
            requesterID: me,
            addresseeID: other,
            status: .accepted,
            createdAt: nil
        )

        XCTAssertEqual(connection.otherUserID(comparedTo: me), other)
        XCTAssertEqual(connection.otherUserID(comparedTo: other), me)
    }

    func testConnectionStatusDecoding() throws {
        let data = #"{"id":"00000000-0000-0000-0000-000000000001","requester_id":"00000000-0000-0000-0000-000000000002","addressee_id":"00000000-0000-0000-0000-000000000003","status":"pending","created_at":"2026-03-08T18:00:00Z"}"#.data(using: .utf8)!
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let decoded = try decoder.decode(Connection.self, from: data)
        XCTAssertEqual(decoded.status, .pending)
    }
}
