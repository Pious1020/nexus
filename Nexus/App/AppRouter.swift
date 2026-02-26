import SwiftUI

struct AppRouter: View {
    @Environment(AppContainer.self) private var container
    @Environment(SessionStore.self) private var sessionStore
    @Environment(GraphStore.self) private var graphStore

    var body: some View {
        ZStack {
            MeshBackgroundView()

            switch sessionStore.bootstrapState {
            case .loading:
                loadingView
            case .signedOut:
                AuthView(
                    viewModel: AuthViewModel(
                        authService: container.authService,
                        sessionStore: sessionStore
                    )
                )
            case .needsProfile:
                ProfileSetupView(
                    viewModel: ProfileSetupViewModel(
                        profileService: container.profileService,
                        sessionStore: sessionStore
                    )
                )
            case .ready:
                RootView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .task(id: "\(sessionStore.currentUserID?.uuidString ?? "no-user")-\(sessionStore.isDemoMode)") {
                        guard let userID = sessionStore.currentUserID,
                              let currentProfile = sessionStore.currentProfile
                        else { return }

                        if sessionStore.isDemoMode {
                            await graphStore.loadDemoGraph(for: userID, currentProfile: currentProfile)
                        } else {
                            await graphStore.startLive(for: userID, currentProfile: currentProfile)
                        }
                    }
            }
        }
        .animation(Motion.snappy, value: sessionStore.bootstrapState)
        .onChange(of: sessionStore.bootstrapState) { _, state in
            guard state != .ready else { return }
            Task {
                await graphStore.stopLive()
            }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(Theme.accent)
            Text("Bootstrapping Nexus")
                .foregroundStyle(Theme.textSecondary)
                .font(.system(.subheadline, design: .rounded))
        }
        .nexusGlassCard(cornerRadius: 22, padding: 18)
        .padding(24)
    }
}
