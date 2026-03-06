import SwiftUI

struct ConnectionsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(SessionStore.self) private var sessionStore
    @Environment(GraphStore.self) private var graphStore

    @State private var viewModel: ConnectionsViewModel?
    @State private var selectedProfile: Profile?

    var body: some View {
        Group {
            if let viewModel {
                content(viewModel)
            } else {
                ProgressView().tint(Theme.accent)
            }
        }
        .task(id: "\(sessionStore.currentUserID?.uuidString ?? "none")-\(sessionStore.isDemoMode)") {
            guard let userID = sessionStore.currentUserID,
                  let currentProfile = sessionStore.currentProfile
            else { return }

            if sessionStore.isDemoMode {
                viewModel = ConnectionsViewModel(
                    demoSnapshot: DemoDataFactory.makeSnapshot(
                        currentUserID: userID,
                        currentProfile: currentProfile
                    )
                )
            } else {
                viewModel = ConnectionsViewModel(
                    currentUserID: userID,
                    currentSchool: currentProfile.school,
                    connectionsService: container.connectionsService,
                    profileService: container.profileService
                )
            }

            if let viewModel {
                await viewModel.onAppear()
            }
        }
    }

    private func content(_ viewModel: ConnectionsViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Connections")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(.red.opacity(0.92))
                }

                SearchBarView(
                    text: Binding(
                        get: { viewModel.searchQuery },
                        set: { viewModel.updateSearchQuery($0) }
                    )
                )

                PendingRequestsSection(
                    pendingIncoming: viewModel.pendingIncoming,
                    onAccept: { item in
                        Task { await viewModel.accept(item) }
                    },
                    onDecline: { item in
                        Task { await viewModel.decline(item) }
                    }
                )

                UserSearchResultsSection(
                    isSearching: viewModel.isSearching,
                    query: viewModel.searchQuery,
                    results: viewModel.searchResults,
                    actionState: { id in viewModel.connectionState(for: id) },
                    onProfileTap: { selectedProfile = $0 },
                    onConnectTap: { profile in
                        Task { await viewModel.sendRequest(to: profile) }
                    }
                )
            }
            .padding(16)
        }
        .refreshable {
            await viewModel.refresh()
        }
        .sheet(item: $selectedProfile) { profile in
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
        .fontDesign(.rounded)
    }
}
