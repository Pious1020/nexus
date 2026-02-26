import SwiftUI

@main
struct NexusApp: App {
    @State private var container: AppContainer
    @State private var sessionStore: SessionStore
    @State private var graphStore: GraphStore

    init() {
        let client = SupabaseClientProvider.shared.client

        let authService = AuthService(client: client)
        let profileService = ProfileService(client: client)
        let connectionsService = ConnectionsService(client: client)
        let realtimeService = RealtimeConnectionsService(client: client)

        let container = AppContainer(
            authService: authService,
            profileService: profileService,
            connectionsService: connectionsService,
            realtimeConnectionsService: realtimeService
        )

        _container = State(initialValue: container)
        _sessionStore = State(initialValue: SessionStore(authService: authService, profileService: profileService))
        _graphStore = State(initialValue: GraphStore(
            connectionsService: connectionsService,
            profileService: profileService,
            realtimeService: realtimeService
        ))
    }

    var body: some Scene {
        WindowGroup {
            AppRouter()
                .environment(container)
                .environment(sessionStore)
                .environment(graphStore)
                .preferredColorScheme(.dark)
                .accentColor(Theme.accent)
                .task {
                    await sessionStore.bootstrap()
                }
        }
    }
}
