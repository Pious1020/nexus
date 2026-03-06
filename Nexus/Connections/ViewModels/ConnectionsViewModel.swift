import Foundation
import Observation

struct PendingRequestItem: Identifiable, Hashable {
    let connection: Connection
    let requester: Profile

    var id: UUID {
        connection.id
    }
}

enum ConnectionActionState: Equatable {
    case connect
    case pending
    case connected
    case incoming

    var title: String {
        switch self {
        case .connect: return "Connect"
        case .pending: return "Pending"
        case .connected: return "Connected"
        case .incoming: return "Incoming"
        }
    }

    var isEnabled: Bool {
        self == .connect
    }
}

@MainActor
@Observable
final class ConnectionsViewModel {
    private let connectionsService: ConnectionsServicing?
    private let profileService: ProfileServicing?

    private let currentUserID: UUID
    private let currentSchool: String
    private let isDemoMode: Bool

    private let debouncer = Debouncer(delay: 0.3)
    private var allConnections: [Connection] = []
    private var demoProfilesByID: [UUID: Profile] = [:]
    private var demoSearchPool: [Profile] = []

    var pendingIncoming: [PendingRequestItem] = []
    var searchQuery = ""
    var searchResults: [Profile] = []

    var isLoading = false
    var isSearching = false
    var errorMessage: String?

    init(
        currentUserID: UUID,
        currentSchool: String,
        connectionsService: ConnectionsServicing,
        profileService: ProfileServicing
    ) {
        self.currentUserID = currentUserID
        self.currentSchool = currentSchool
        self.connectionsService = connectionsService
        self.profileService = profileService
        self.isDemoMode = false
    }

    init(demoSnapshot: DemoSnapshot) {
        self.currentUserID = demoSnapshot.currentUserID
        self.currentSchool = demoSnapshot.currentProfile.school
        self.connectionsService = nil
        self.profileService = nil
        self.isDemoMode = true

        self.allConnections = demoSnapshot.allConnections
        self.demoProfilesByID = Dictionary(uniqueKeysWithValues: demoSnapshot.profiles.map { ($0.id, $0) })
        self.demoSearchPool = demoSnapshot.profiles.filter { $0.id != demoSnapshot.currentUserID }
        self.pendingIncoming = demoSnapshot.pendingIncoming.compactMap { connection in
            guard let profile = demoProfilesByID[connection.requesterID] else { return nil }
            return PendingRequestItem(connection: connection, requester: profile)
        }
    }

    func onAppear() async {
        await refresh()
    }

    func refresh() async {
        if isDemoMode {
            pendingIncoming = allConnections
                .filter { $0.status == .pending && $0.addresseeID == currentUserID }
                .compactMap { connection in
                    guard let requester = demoProfilesByID[connection.requesterID] else { return nil }
                    return PendingRequestItem(connection: connection, requester: requester)
                }

            await runSearchNow(force: true)
            return
        }

        guard let connectionsService, let profileService else { return }

        isLoading = true
        errorMessage = nil

        do {
            async let pendingTask = connectionsService.fetchPendingIncoming(for: currentUserID)
            async let allTask = connectionsService.fetchAllConnections(for: currentUserID)

            let pending = try await pendingTask
            allConnections = try await allTask

            let requesterIDs = pending.map(\.requesterID)
            let requesterProfiles = try await profileService.fetchProfiles(ids: requesterIDs)
            let profileMap = Dictionary(uniqueKeysWithValues: requesterProfiles.map { ($0.id, $0) })

            pendingIncoming = pending.compactMap { connection in
                guard let requester = profileMap[connection.requesterID] else { return nil }
                return PendingRequestItem(connection: connection, requester: requester)
            }

            await runSearchNow(force: true)
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }

        isLoading = false
    }

    func updateSearchQuery(_ query: String) {
        searchQuery = query
        debouncer.schedule { [weak self] in
            await self?.runSearchNow(force: false)
        }
    }

    func connectionState(for profileID: UUID) -> ConnectionActionState {
        guard let relationship = relationship(with: profileID) else {
            return .connect
        }

        switch relationship.status {
        case .accepted:
            return .connected
        case .pending:
            if relationship.requesterID == currentUserID {
                return .pending
            }
            return .incoming
        }
    }

    func sendRequest(to profile: Profile) async {
        guard connectionState(for: profile.id) == .connect else { return }

        if isDemoMode {
            allConnections.append(
                Connection(
                    id: UUID(),
                    requesterID: currentUserID,
                    addresseeID: profile.id,
                    status: .pending,
                    createdAt: Date()
                )
            )
            await refresh()
            return
        }

        guard let connectionsService else { return }

        do {
            try await connectionsService.sendConnectionRequest(from: currentUserID, to: profile.id)
            allConnections = try await connectionsService.fetchAllConnections(for: currentUserID)
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }

    func accept(_ item: PendingRequestItem) async {
        if isDemoMode {
            allConnections = allConnections.map { connection in
                guard connection.id == item.connection.id else { return connection }
                return Connection(
                    id: connection.id,
                    requesterID: connection.requesterID,
                    addresseeID: connection.addresseeID,
                    status: .accepted,
                    createdAt: connection.createdAt
                )
            }
            await refresh()
            return
        }

        guard let connectionsService else { return }

        do {
            try await connectionsService.acceptRequest(connectionID: item.connection.id, actingUserID: currentUserID)
            await refresh()
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }

    func decline(_ item: PendingRequestItem) async {
        if isDemoMode {
            allConnections.removeAll { $0.id == item.connection.id }
            await refresh()
            return
        }

        guard let connectionsService else { return }

        do {
            try await connectionsService.declineRequest(connectionID: item.connection.id, actingUserID: currentUserID)
            await refresh()
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }

    private func runSearchNow(force: Bool) async {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)

        guard force || trimmed.count >= 2 else {
            searchResults = []
            return
        }

        if trimmed.count < 2 {
            searchResults = []
            return
        }

        isSearching = true
        defer { isSearching = false }

        if isDemoMode {
            let token = trimmed.lowercased()
            searchResults = demoSearchPool
                .filter {
                    $0.name.lowercased().contains(token) ||
                    $0.school.lowercased().contains(token)
                }
                .sorted(by: { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
            return
        }

        guard let profileService else { return }

        do {
            searchResults = try await profileService.searchProfiles(
                query: trimmed,
                school: currentSchool,
                excluding: currentUserID
            )
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }

    private func relationship(with otherID: UUID) -> Connection? {
        allConnections.first { connection in
            let ids: Set<UUID> = [connection.requesterID, connection.addresseeID]
            return ids == Set([currentUserID, otherID])
        }
    }
}
