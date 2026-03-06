import Foundation
import SpriteKit

enum GraphNodeFactory {
    static func makeNode(for graphNode: GraphNode, reduceMotion: Bool) -> SKNode {
        let container = SKNode()
        container.name = "node-\(graphNode.id.uuidString)"

        let radius = GlowStyle.nodeRadius(for: graphNode.degree)

        let outer = SKShapeNode(circleOfRadius: radius)
        outer.fillColor = Theme.accent.uiColor.withAlphaComponent(graphNode.degree == .center ? 0.45 : 0.3)
        outer.strokeColor = UIColor.white.withAlphaComponent(0.7)
        outer.lineWidth = graphNode.degree == .center ? 1.4 : 0.9
        outer.glowWidth = GlowStyle.nodeGlow(for: graphNode.degree)
        outer.alpha = graphNode.degree == .second ? 0.78 : 0.96

        let inner = SKShapeNode(circleOfRadius: radius * 0.48)
        inner.fillColor = UIColor.white.withAlphaComponent(graphNode.degree == .center ? 0.34 : 0.18)
        inner.strokeColor = .clear

        let label = SKLabelNode(text: graphNode.profile.name)
        label.fontName = "SFProRounded-Bold"
        label.fontSize = graphNode.degree == .center ? 14 : 11
        label.fontColor = UIColor.white.withAlphaComponent(0.92)
        label.position = CGPoint(x: 0, y: -(radius + 18))
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center

        container.addChild(outer)
        container.addChild(inner)
        container.addChild(label)

        if !reduceMotion {
            let pulse = SKAction.sequence([
                .scale(to: 1.04, duration: 1.45),
                .scale(to: 0.97, duration: 1.45)
            ])
            outer.run(.repeatForever(pulse))
        }

        return container
    }
}
