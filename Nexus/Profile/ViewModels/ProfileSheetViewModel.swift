import Foundation
import Observation

@MainActor
@Observable
final class ProfileSheetViewModel {
    enum RelationshipState {
        case connect
        case pending
        case connected

        var title: String {
            switch self {
            case .connect: return "Connect"
            case .pending: return "Pending"
            case .connected: return "Connected"
            }
        }

        var isEnabled: Bool {
            switch self {
            case .connect: return true
            case .pending, .connected: return false
            }
        }
    }

    private let currentUserID: UUID
    private let connectionsService: ConnectionsServicing
    private let graphStore: GraphStore
    private let isDemoMode: Bool

    let profile: Profile

    var relationshipState: RelationshipState = .connect
    var mutualConnectionsCount = 0
    var isLoading = false
    var errorMessage: String?

    init(
        profile: Profile,
        currentUserID: UUID,
        connectionsService: ConnectionsServicing,
        graphStore: GraphStore,
        isDemoMode: Bool
    ) {
        self.profile = profile
        self.currentUserID = currentUserID
        self.connectionsService = connectionsService
        self.graphStore = graphStore
        self.isDemoMode = isDemoMode
    }

    func load() async {
        guard profile.id != currentUserID else {
            relationshipState = .connected
            mutualConnectionsCount = 0
            return
        }

        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        mutualConnectionsCount = graphStore.mutualConnectionsCount(between: currentUserID, and: profile.id)

        if isDemoMode {
            relationshipState = graphStore.adjacency[currentUserID]?.contains(profile.id) == true ? .connected : .connect
            return
        }

        do {
            let relationship = try await connectionsService.fetchRelationship(between: currentUserID, and: profile.id)

            if let relationship {
                switch relationship.status {
                case .accepted:
                    relationshipState = .connected
                case .pending:
                    relationshipState = .pending
                }
            } else {
                relationshipState = .connect
            }
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }

    func triggerPrimaryAction() async {
        guard relationshipState == .connect else { return }

        if isDemoMode {
            relationshipState = .pending
            return
        }

        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        do {
            try await connectionsService.sendConnectionRequest(from: currentUserID, to: profile.id)
            relationshipState = .pending
        } catch {
            errorMessage = SupabaseErrorMapper.message(for: error)
        }
    }
}
