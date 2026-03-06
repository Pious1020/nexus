import Foundation
import Observation

@MainActor
@Observable
final class GraphViewModel {
    private let graphStore: GraphStore

    var selectedProfile: Profile?

    init(graphStore: GraphStore) {
        self.graphStore = graphStore
    }

    var nodes: [GraphNode] {
        graphStore.nodes
    }

    var edges: [GraphEdge] {
        graphStore.edges
    }

    var isLoading: Bool {
        graphStore.isLoading
    }

    var errorMessage: String? {
        graphStore.errorMessage
    }

    func onNodeTapped(_ node: GraphNode) {
        selectedProfile = node.profile
    }

    func closeProfileSheet() {
        selectedProfile = nil
    }
}
