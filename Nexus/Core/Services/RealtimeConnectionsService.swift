import Foundation
import Realtime
import Supabase

protocol RealtimeConnectionsServicing: Sendable {
    @MainActor
    func subscribe(userID: UUID, onConnectionChanged: @escaping @Sendable () -> Void, onError: @escaping @Sendable (Error) -> Void) async

    @MainActor
    func unsubscribe() async
}

@MainActor
final class RealtimeConnectionsService: RealtimeConnectionsServicing {
    private let client: SupabaseClient
    private var channel: RealtimeChannelV2?
    private var listenerTask: Task<Void, Never>?

    init(client: SupabaseClient) {
        self.client = client
    }

    func subscribe(userID: UUID, onConnectionChanged: @escaping @Sendable () -> Void, onError: @escaping @Sendable (Error) -> Void) async {
        await unsubscribe()

        let channel = client.channel("public:connections:\(userID.uuidString)")
        let changes = channel.postgresChange(AnyAction.self, schema: "public", table: "connections")

        listenerTask = Task {
            for await _ in changes {
                guard !Task.isCancelled else { return }
                onConnectionChanged()
            }
        }

        _ = await channel.subscribe()
        self.channel = channel
    }

    func unsubscribe() async {
        listenerTask?.cancel()
        listenerTask = nil

        if let channel {
            _ = await channel.unsubscribe()
        }
        channel = nil
    }
}
