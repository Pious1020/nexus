import SwiftUI

struct MeshBackgroundView: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate

            GeometryReader { proxy in
                ZStack {
                    Theme.background

                    movingBlob(
                        color: Theme.accent.opacity(0.14),
                        size: proxy.size,
                        x: 0.28 + 0.18 * sin(time * 0.23),
                        y: 0.22 + 0.14 * cos(time * 0.19),
                        radius: 240
                    )

                    movingBlob(
                        color: Theme.accentSoft.opacity(0.1),
                        size: proxy.size,
                        x: 0.74 + 0.12 * cos(time * 0.17),
                        y: 0.36 + 0.17 * sin(time * 0.21),
                        radius: 300
                    )

                    movingBlob(
                        color: Theme.backgroundSecondary.opacity(0.82),
                        size: proxy.size,
                        x: 0.48 + 0.08 * sin(time * 0.13),
                        y: 0.82 + 0.11 * cos(time * 0.16),
                        radius: 320
                    )

                    LinearGradient(
                        colors: [Theme.background.opacity(0.95), Theme.background.opacity(0.8), Theme.background],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .compositingGroup()
                .drawingGroup(opaque: false)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
        }
    }

    private func movingBlob(color: Color, size: CGSize, x: Double, y: Double, radius: CGFloat) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color, .clear],
                    center: .center,
                    startRadius: 1,
                    endRadius: radius
                )
            )
            .frame(width: radius * 2, height: radius * 2)
            .position(x: size.width * x, y: size.height * y)
            .blur(radius: 18)
    }
}
