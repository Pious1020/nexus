import XCTest
@testable import Nexus

final class GraphLayoutEngineTests: XCTestCase {
    func testBuildsCenterFirstAndSecondDegreeNodes() {
        let me = UUID()
        let firstA = UUID()
        let firstB = UUID()
        let second = UUID()

        let profiles = [
            Profile(id: me, name: "Me", grade: "11", school: "NHS", avatarURL: nil, createdAt: nil),
            Profile(id: firstA, name: "A", grade: "11", school: "NHS", avatarURL: nil, createdAt: nil),
            Profile(id: firstB, name: "B", grade: "11", school: "NHS", avatarURL: nil, createdAt: nil),
            Profile(id: second, name: "C", grade: "11", school: "NHS", avatarURL: nil, createdAt: nil)
        ]

        let map = Dictionary(uniqueKeysWithValues: profiles.map { ($0.id, $0) })

        let connections = [
            Connection(id: UUID(), requesterID: me, addresseeID: firstA, status: .accepted, createdAt: nil),
            Connection(id: UUID(), requesterID: me, addresseeID: firstB, status: .accepted, createdAt: nil),
            Connection(id: UUID(), requesterID: firstA, addresseeID: second, status: .accepted, createdAt: nil)
        ]

        let graph = GraphLayoutEngine.makeGraph(
            currentUserID: me,
            profilesByID: map,
            acceptedConnections: connections
        )

        XCTAssertEqual(graph.nodes.filter { $0.degree == .center }.count, 1)
        XCTAssertEqual(graph.nodes.filter { $0.degree == .first }.count, 2)
        XCTAssertEqual(graph.nodes.filter { $0.degree == .second }.count, 1)
        XCTAssertFalse(graph.edges.isEmpty)
    }
}
