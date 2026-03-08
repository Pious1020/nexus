import XCTest
@testable import Nexus

@MainActor
final class ConnectionsViewModelTests: XCTestCase {
    func testConnectionStateReflectsConnected() async {
        let me = UUID()
        let other = UUID()

        let connectionsService = MockConnectionsService(
            all: [Connection(id: UUID(), requesterID: me, addresseeID: other, status: .accepted, createdAt: nil)]
        )

        let vm = ConnectionsViewModel(
            currentUserID: me,
            currentSchool: "NHS",
            connectionsService: connectionsService,
            profileService: MockProfilesService()
        )

        await vm.onAppear()

        XCTAssertEqual(vm.connectionState(for: other), .connected)
    }

    func testShortSearchQueryReturnsEmpty() async {
        let vm = ConnectionsViewModel(
            currentUserID: UUID(),
            currentSchool: "NHS",
            connectionsService: MockConnectionsService(all: []),
            profileService: MockProfilesService()
        )

        vm.updateSearchQuery("a")
        try? await Task.sleep(nanoseconds: 400_000_000)

        XCTAssertTrue(vm.searchResults.isEmpty)
    }
}

private struct MockConnectionsService: ConnectionsServicing {
    let all: [Connection]

    func sendConnectionRequest(from requesterID: UUID, to addresseeID: UUID) async throws {}
    func fetchPendingIncoming(for userID: UUID) async throws -> [Connection] { [] }
    func acceptRequest(connectionID: UUID, actingUserID: UUID) async throws {}
    func declineRequest(connectionID: UUID, actingUserID: UUID) async throws {}
    func fetchAcceptedConnections(involving userID: UUID) async throws -> [Connection] { all.filter { $0.status == .accepted } }
    func fetchAcceptedConnections(for userIDs: [UUID]) async throws -> [Connection] { all.filter { $0.status == .accepted } }
    func fetchAllConnections(for userID: UUID) async throws -> [Connection] { all }

    func fetchRelationship(between lhs: UUID, and rhs: UUID) async throws -> Connection? {
        all.first {
            Set([$0.requesterID, $0.addresseeID]) == Set([lhs, rhs])
        }
    }
}

private struct MockProfilesService: ProfileServicing {
    func fetchProfile(id: UUID) async throws -> Profile? { nil }
    func fetchProfiles(ids: [UUID]) async throws -> [Profile] { [] }
    func upsertProfile(id: UUID, name: String, grade: String, school: String) async throws {}
    func searchProfiles(query: String, school: String, excluding userID: UUID) async throws -> [Profile] { [] }
}
