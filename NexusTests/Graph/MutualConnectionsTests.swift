import XCTest
@testable import Nexus

final class MutualConnectionsTests: XCTestCase {
    func testMutualCount() {
        let a = UUID()
        let b = UUID()
        let c = UUID()
        let d = UUID()

        let connections = [
            Connection(id: UUID(), requesterID: a, addresseeID: c, status: .accepted, createdAt: nil),
            Connection(id: UUID(), requesterID: b, addresseeID: c, status: .accepted, createdAt: nil),
            Connection(id: UUID(), requesterID: a, addresseeID: d, status: .accepted, createdAt: nil),
            Connection(id: UUID(), requesterID: b, addresseeID: d, status: .accepted, createdAt: nil)
        ]

        let adjacency = GraphLayoutEngine.buildAdjacency(connections: connections)
        XCTAssertEqual(GraphLayoutEngine.mutualConnectionsCount(adjacency: adjacency, lhs: a, rhs: b), 2)
    }
}
