import SwiftUI

struct PendingRequestsSection: View {
    let pendingIncoming: [PendingRequestItem]
    let onAccept: (PendingRequestItem) -> Void
    let onDecline: (PendingRequestItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Incoming Requests")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)

            if pendingIncoming.isEmpty {
                Text("No pending requests.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .nexusGlassCard(cornerRadius: 16, padding: 12)
            } else {
                ForEach(pendingIncoming) { item in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Theme.accent.opacity(0.22))
                            .frame(width: 36, height: 36)
                            .overlay {
                                Text(String(item.requester.name.prefix(1)).uppercased())
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    .foregroundStyle(Theme.textPrimary)
                                    .allowsHitTesting(false)
                            }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.requester.name)
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(Theme.textPrimary)
                            Text("\(item.requester.grade) • \(item.requester.school)")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(Theme.textSecondary)
                        }

                        Spacer(minLength: 8)

                        HStack(spacing: 6) {
                            Button("Accept") {
                                onAccept(item)
                            }
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay {
                                Capsule()
                                    .stroke(Theme.accent.opacity(0.6), lineWidth: 0.8)
                                    .allowsHitTesting(false)
                            }

                            Button("Decline") {
                                onDecline(item)
                            }
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay {
                                Capsule()
                                    .stroke(Theme.border, lineWidth: 0.8)
                                    .allowsHitTesting(false)
                            }
                        }
                    }
                    .nexusGlassCard(cornerRadius: 16, padding: 12)
                }
            }
        }
    }
}
