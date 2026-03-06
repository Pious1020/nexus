import Foundation
import SpriteKit

final class GraphScene: SKScene {
    var onNodeTapped: ((GraphNode) -> Void)?

    private var graphNodes: [GraphNode] = []
    private var graphEdges: [GraphEdge] = []
    private var reduceMotion = false
    private var nodeMap: [UUID: GraphNode] = [:]

    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .resizeFill
        backgroundColor = .clear
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    func updateGraph(nodes: [GraphNode], edges: [GraphEdge], reduceMotion: Bool) {
        self.graphNodes = nodes
        self.graphEdges = edges
        self.reduceMotion = reduceMotion
        render()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        render()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let touchedNode = atPoint(touch.location(in: self))

        guard let id = resolveNodeID(from: touchedNode), let graphNode = nodeMap[id] else {
            return
        }

        onNodeTapped?(graphNode)
    }

    private func render() {
        removeAllChildren()

        guard !graphNodes.isEmpty else { return }

        nodeMap = Dictionary(uniqueKeysWithValues: graphNodes.map { ($0.id, $0) })

        for edge in graphEdges {
            guard let fromNode = nodeMap[edge.fromID], let toNode = nodeMap[edge.toID] else { continue }
            let edgeSprite = GraphEdgeFactory.makeEdge(
                from: translated(fromNode.position),
                to: translated(toNode.position),
                reduceMotion: reduceMotion
            )
            addChild(edgeSprite)
        }

        for node in graphNodes {
            let sprite = GraphNodeFactory.makeNode(for: node, reduceMotion: reduceMotion)
            sprite.position = translated(node.position)
            addChild(sprite)
        }
    }

    private func translated(_ point: CGPoint) -> CGPoint {
        CGPoint(x: size.width / 2 + point.x, y: size.height / 2 + point.y)
    }

    private func resolveNodeID(from touchedNode: SKNode?) -> UUID? {
        var current = touchedNode
        while let node = current {
            if let name = node.name,
               name.hasPrefix("node-"),
               let id = UUID(uuidString: String(name.dropFirst(5))) {
                return id
            }
            current = node.parent
        }
        return nil
    }
}
