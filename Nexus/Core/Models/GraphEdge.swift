import Foundation

struct GraphEdge: Identifiable, Hashable {
    let id: String
    let fromID: UUID
    let toID: UUID

    init(fromID: UUID, toID: UUID) {
        let sorted = [fromID.uuidString, toID.uuidString].sorted()
        self.id = sorted.joined(separator: "::")
        self.fromID = fromID
        self.toID = toID
    }
}
