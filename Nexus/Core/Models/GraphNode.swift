import CoreGraphics
import Foundation

enum GraphDegree: Int, Hashable {
    case center = 0
    case first = 1
    case second = 2
}

struct GraphNode: Identifiable, Hashable {
    let id: UUID
    let profile: Profile
    let degree: GraphDegree
    let position: CGPoint
}
