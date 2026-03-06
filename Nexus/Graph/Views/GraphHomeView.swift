import SwiftUI

struct GraphHomeView: View {
    @Environment(AppContainer.self) private var container
    @Environment(GraphStore.self) private var graphStore
    @Environment(SessionStore.self) private var sessionStore

    @State private var viewModel: GraphViewModel?

    var body: some View {
        Group {
            if let viewModel {
                content(viewModel)
            } else {
                ProgressView().tint(Theme.accent)
            }
        }
        .task {
            if viewModel == nil {
                viewModel = GraphViewModel(graphStore: graphStore)
            }
        }
    }

    @ViewBuilder
    private func content(_ viewModel: GraphViewModel) -> some View {
        VStack(spacing: 12) {
            headerCard

            if viewModel.isLoading && viewModel.nodes.isEmpty {
                Spacer()
                ProgressView("Loading graph...")
                    .tint(Theme.accent)
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
            } else if viewModel.nodes.isEmpty {
                Spacer()
                Text("No connections yet. Add classmates in Connections.")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(24)
                    .nexusGlassCard(cornerRadius: 20, padding: 18)
                    .padding(.horizontal, 20)
                Spacer()
            } else {
                GraphSceneContainerView(
                    nodes: viewModel.nodes,
                    edges: viewModel.edges,
                    onNodeTap: { node in
                        withAnimation(Motion.snappy) {
                            viewModel.onNodeTapped(node)
                        }
                    }
                )
                .nexusGlassCard(cornerRadius: 22, padding: 10)
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }
        }
        .padding(.top, 8)
        .sheet(item: Binding(
            get: { viewModel.selectedProfile },
            set: { _ in viewModel.closeProfileSheet() }
        )) { profile in
            if let currentUserID = sessionStore.currentUserID {
                ProfileSheetView(
                    profile: profile,
                    currentUserID: currentUserID,
                    connectionsService: container.connectionsService,
                    graphStore: graphStore,
                    isDemoMode: sessionStore.isDemoMode
                )
                .presentationDetents([.medium, .large])
                .presentationBackground(.ultraThinMaterial)
            }
        }
        .overlay(alignment: .bottom) {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.red.opacity(0.9))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(Theme.border, lineWidth: 0.8)
                            .allowsHitTesting(false)
                    }
                    .padding(.bottom, 12)
            }
        }
    }

    private var headerCard: some View {
        VStack(spacing: 3) {
            Text(sessionStore.currentProfile?.school ?? "Nexus")
                .font(.system(size: 19, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text(sessionStore.isDemoMode ? "Demo social graph" : "Live social graph")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .nexusGlassCard(cornerRadius: 18, padding: 12)
        .padding(.horizontal, 14)
    }
}
