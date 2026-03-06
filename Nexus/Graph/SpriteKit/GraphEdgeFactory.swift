import CoreGraphics
import Foundation
import SpriteKit

enum GraphEdgeFactory {
    static func makeEdge(from: CGPoint, to: CGPoint, reduceMotion: Bool) -> SKNode {
        let container = SKNode()

        let path = CGMutablePath()
        path.move(to: from)
        path.addLine(to: to)

        let edge = SKShapeNode(path: path)
        edge.strokeColor = Theme.accent.uiColor.withAlphaComponent(0.35)
        edge.lineWidth = 1.0
        edge.glowWidth = 1.6
        edge.zPosition = -10

        let pulse = SKAction.sequence([
            .fadeAlpha(to: 0.25, duration: 1.1),
            .fadeAlpha(to: 0.85, duration: 1.1)
        ])
        edge.run(.repeatForever(pulse))

        container.addChild(edge)

        guard !reduceMotion else { return container }

        let tracer = SKShapeNode(circleOfRadius: 1.8)
        tracer.fillColor = UIColor.white.withAlphaComponent(0.95)
        tracer.strokeColor = .clear
        tracer.glowWidth = 6
        tracer.position = from
        tracer.zPosition = -9

        let travel = SKAction.follow(path, asOffset: false, orientToPath: false, duration: 2.2)
        let fade = SKAction.sequence([
            .fadeAlpha(to: 0.25, duration: 1.1),
            .fadeAlpha(to: 1.0, duration: 1.1)
        ])

        tracer.run(.repeatForever(travel))
        tracer.run(.repeatForever(fade))

        container.addChild(tracer)
        return container
    }
}
