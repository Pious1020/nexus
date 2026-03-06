import SwiftUI

struct UserSearchResultsSection: View {
    let isSearching: Bool
    let query: String
    let results: [Profile]
    let actionState: (UUID) -> ConnectionActionState
    let onProfileTap: (Profile) -> Void
    let onConnectTap: (Profile) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Find Classmates")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)

            if isSearching {
                ProgressView("Searching...")
                    .tint(Theme.accent)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .nexusGlassCard(cornerRadius: 16, padding: 12)
            } else if query.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 {
                Text("Type at least 2 characters to search.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .nexusGlassCard(cornerRadius: 16, padding: 12)
            } else if results.isEmpty {
                Text("No matching users.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .nexusGlassCard(cornerRadius: 16, padding: 12)
            } else {
                ForEach(results) { profile in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(profile.name)
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(Theme.textPrimary)
                            Text("\(profile.grade) • \(profile.school)")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(Theme.textSecondary)
                        }

                        Spacer(minLength: 8)

                        let state = actionState(profile.id)
                        Button(state.title) {
                            onConnectTap(profile)
                        }
                        .disabled(!state.isEnabled)
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay {
                            Capsule().stroke(
                                state.isEnabled ? Theme.accent.opacity(0.6) : Theme.border,
                                lineWidth: 0.8
                            )
                            .allowsHitTesting(false)
                        }
                        .foregroundStyle(state.isEnabled ? Theme.textPrimary : Theme.textSecondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onProfileTap(profile)
                    }
                    .nexusGlassCard(cornerRadius: 16, padding: 12)
                }
            }
        }
    }
}
