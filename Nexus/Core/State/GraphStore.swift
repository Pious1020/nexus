import Foundation
import Observation

@MainActor
@Observable
final class GraphStore {
    private let connectionsService: ConnectionsServicing
    private let profileService: ProfileServicing
    private let realtimeService: RealtimeConnectionsServicing

    private var loadedUserID: UUID?
    private var liveProfileSnapshot: Profile?

    var nodes: [GraphNode] = []
    var edges: [GraphEdge] = []
    var profilesByID: [UUID: Profile] = [:]
    var adjacency: [UUID: Set<UUID>] = [:]

    var isLoading = false
    var errorMessage: String?

    private let refreshDebouncer = Debouncer(delay: 0.2)

    init(
        connectionsService: ConnectionsServicing,
        profileService: ProfileServicing,
        realtimeService: RealtimeConnectionsServicing
    ) {
        self.connectionsService = connectionsService
        self.profileService = profileService
        self.realtimeService = realtimeService
    }

    func startLive(for userID: UUID, currentProfile: Profile) async {
        loadedUserID = userID
        liveProfileSnapshot = currentProfile

        await reloadGraph(for: userID, fallbackProfile: currentProfile)

        await realtimeService.subscribe(
            userID: userID,
            onConnectionChanged: { [weak self] in
                guard let self else { return }
                self.refreshDebouncer.schedule {
                    guard let userID = await MainActor.run(body: { self.loadedUserID }),
                          let profile = await MainActor.run(body: { self.liveProfileSnapshot })
                    else { return }
                    await self.reloadGraph(for: userID, fallbackProfile: profile)
                }
            },
            onError: { [weak self] error in
                guard let self else { return }
                Task { @MainActor in
                    self.errorMessage = SupabaseErrorMapper.message(for: error)
                }
            }
        )
    }

    func stopLive() async {
        await realtimeService.unsubscribe()
        refreshDebouncer.cancel()
    }

    func loadDemoGraph(for userID: UUID, currentProfile: Profile) async {
        await realtimeService.unsubscribe()
        refreshDebouncer.cancel()

        isLoading = true
        errorMessage = nil

        let snapshot = DemoDataFactory.makeSnapshot(currentUserID: userID, currentProfile: currentProfile)
        let profiles = Dictionary(uniqueKeysWithValues: snapshot.profiles.map { ($0.id, $0) })
        let graph = GraphLayoutEngine.makeGraph(
            currentUserID: userID,
            profilesByID: profiles,
            acceptedConnections: snapshot.acceptedConnections
        )

        profilesByID = profiles
        nodes = graph.nodes
        edges = graph.edges
        adjacency = GraphLayoutEngine.buildAdjacency(connections: snapshot.acceptedConnections)
        liveProfileSnapshot = currentProfile
        loadedUserID = userID
        isLoading = false
    }

    func reloadGraph(for userID: UUID, fallbackProfile: Profile) async {
        isLoading = true
        errorMessage = nil

        do {
            let firstHop = try await connectionsService.fetchAcceptedConnections(involving: userID)
            let firstDegreeIDs = Set(firstHop.compactMap { $0.otherUserID(comparedTo: userID) })
            let secondHop = try await connectionsService.fetchAcceptedConnections(for: Array(firstDegreeIDs))

            let dedupedConnections = Dictionary(
                uniqueKeysWithValues: (firstHop + secondHop).map { ($0.id, $0) }
            ).values.sorted(by: { ($0.createdAt ?? .distantPast) < ($1.createdAt ?? .distantPast) })

            var allProfileIDs: Set<UUID> = [userID]
            dedupedConnections.forEach {
                allProfileIDs.insert($0.requesterID)
                allProfileIDs.insert($0.addresseeID)
            }

            let profiles = try await profileService.fetchProfiles(ids: Array(allProfileIDs))
            var profileMap = Dictionary(uniqueKeysWithValues: profiles.map { ($0.id, $0) })

            if profileMap[userID] == nil {
                profileMap[userID] = fallbackProfile
            }

            let graph = GraphLayoutEngine.makeGraph(
                currentUserID: userID,
                profilesByID: profileMap,
                acceptedConnections: dedupedConnections
            )

            profilesByID = profileMap
            nodes = graph.nodes
            edges = graph.edges
            adjacency = GraphLayoutEngine.buildAdjacency(connections: dedupedConnections)
            liveProfileSnapshot = profileMap[userID]
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }

        isLoading = false
    }

    func profile(for id: UUID) -> Profile? {
        profilesByID[id]
    }

    func mutualConnectionsCount(between lhs: UUID, and rhs: UUID) -> Int {
        GraphLayoutEngine.mutualConnectionsCount(adjacency: adjacency, lhs: lhs, rhs: rhs)
    }
}
