import SwiftUI

struct LiquidFieldModifier: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Theme.border.opacity(0.85), lineWidth: 0.8)
                    .allowsHitTesting(false)
            }
            .nexusGlassBackground(in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct LiquidPrimaryButtonModifier: ViewModifier {
    let enabled: Bool
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .foregroundStyle(enabled ? Theme.textPrimary : Theme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Theme.accent.opacity(enabled ? 0.24 : 0.12))
                }
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(enabled ? Theme.accent.opacity(0.55) : Theme.border, lineWidth: 0.9)
                    .allowsHitTesting(false)
            }
            .nexusGlassBackground(in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct LiquidSecondaryButtonModifier: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Theme.border.opacity(0.9), lineWidth: 0.8)
                    .allowsHitTesting(false)
            }
            .nexusGlassBackground(in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

extension View {
    func nexusLiquidField(cornerRadius: CGFloat = 14) -> some View {
        modifier(LiquidFieldModifier(cornerRadius: cornerRadius))
    }

    func nexusPrimaryCTA(enabled: Bool = true, cornerRadius: CGFloat = 14) -> some View {
        modifier(LiquidPrimaryButtonModifier(enabled: enabled, cornerRadius: cornerRadius))
    }

    func nexusSecondaryCTA(cornerRadius: CGFloat = 14) -> some View {
        modifier(LiquidSecondaryButtonModifier(cornerRadius: cornerRadius))
    }
}
