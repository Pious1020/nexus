import SwiftUI

enum GlowStyle {
    static func nodeRadius(for degree: GraphDegree) -> CGFloat {
        switch degree {
        case .center:
            return 36
        case .first:
            return 24
        case .second:
            return 18
        }
    }

    static func nodeGlow(for degree: GraphDegree) -> CGFloat {
        switch degree {
        case .center:
            return 16
        case .first:
            return 11
        case .second:
            return 8
        }
    }
}

extension View {
    func nexusGlow(_ color: Color = Theme.accent, radius: CGFloat = 18) -> some View {
        shadow(color: color.opacity(0.32), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.18), radius: radius * 1.6, x: 0, y: 0)
    }
}
