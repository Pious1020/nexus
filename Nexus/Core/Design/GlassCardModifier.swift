import SwiftUI

struct GlassCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    let contentPadding: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content
                .padding(contentPadding)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.08), .white.opacity(0.02)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .allowsHitTesting(false)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Theme.border, lineWidth: 0.9)
                        .allowsHitTesting(false)
                }
                .nexusGlassBackground(in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            content
                .padding(contentPadding)
                .background(
                    .regularMaterial,
                    in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Theme.border, lineWidth: 0.9)
                        .allowsHitTesting(false)
                }
        }
    }
}

extension View {
    @ViewBuilder
    func nexusGlassBackground<S: Shape>(in shape: S) -> some View {
#if os(visionOS)
        self.glassBackgroundEffect(in: shape)
#else
        self
#endif
    }

    func nexusGlassCard(cornerRadius: CGFloat = 24, padding: CGFloat = 16) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, contentPadding: padding))
    }
}
