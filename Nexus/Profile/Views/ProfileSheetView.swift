import SwiftUI

struct ProfileSheetView: View {
    @State var viewModel: ProfileSheetViewModel

    init(
        profile: Profile,
        currentUserID: UUID,
        connectionsService: ConnectionsServicing,
        graphStore: GraphStore,
        isDemoMode: Bool
    ) {
        _viewModel = State(initialValue: ProfileSheetViewModel(
            profile: profile,
            currentUserID: currentUserID,
            connectionsService: connectionsService,
            graphStore: graphStore,
            isDemoMode: isDemoMode
        ))
    }

    var body: some View {
        ZStack {
            MeshBackgroundView()

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Theme.accent.opacity(0.22))
                        .frame(width: 54, height: 54)
                        .overlay {
                            Text(initials(viewModel.profile.name))
                                .font(.system(.headline, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)
                                .allowsHitTesting(false)
                        }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.profile.name)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.textPrimary)
                        Text("\(viewModel.profile.grade) • \(viewModel.profile.school)")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Mutual connections")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                    Text("\(viewModel.mutualConnectionsCount)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .nexusGlassCard(cornerRadius: 18, padding: 12)

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(.red.opacity(0.92))
                }

                Button {
                    Task { await viewModel.triggerPrimaryAction() }
                } label: {
                    HStack(spacing: 10) {
                        if viewModel.isLoading {
                            ProgressView().tint(Theme.textPrimary)
                        }
                        Text(viewModel.relationshipState.title)
                            .font(.system(.headline, design: .rounded).weight(.semibold))
                    }
                    .nexusPrimaryCTA(enabled: viewModel.relationshipState.isEnabled && !viewModel.isLoading)
                }
                .disabled(!viewModel.relationshipState.isEnabled || viewModel.isLoading)

                Spacer(minLength: 0)
            }
            .padding(18)
            .nexusGlassCard(cornerRadius: 26, padding: 16)
            .padding(14)
        }
        .task {
            await viewModel.load()
        }
        .fontDesign(.rounded)
    }

    private func initials(_ name: String) -> String {
        let parts = name.split(separator: " ")
        let first = parts.first?.first.map(String.init) ?? ""
        let second = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (first + second).uppercased()
    }
}
