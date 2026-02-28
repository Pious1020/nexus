import Foundation
import Observation

@MainActor
@Observable
final class AppContainer {
    let authService: AuthServicing
    let profileService: ProfileServicing
    let connectionsService: ConnectionsServicing
    let realtimeConnectionsService: RealtimeConnectionsServicing

    init(
        authService: AuthServicing,
        profileService: ProfileServicing,
        connectionsService: ConnectionsServicing,
        realtimeConnectionsService: RealtimeConnectionsServicing
    ) {
        self.authService = authService
        self.profileService = profileService
        self.connectionsService = connectionsService
        self.realtimeConnectionsService = realtimeConnectionsService
    }
}
