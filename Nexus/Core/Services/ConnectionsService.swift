import Foundation
import Supabase

enum ConnectionsServiceError: LocalizedError {
    case selfRequest
    case duplicateRequest

    var errorDescription: String? {
        switch self {
        case .selfRequest:
            return "You cannot send a connection request to yourself."
        case .duplicateRequest:
            return "A request already exists between these users."
        }
    }
}

protocol ConnectionsServicing: Sendable {
    func sendConnectionRequest(from requesterID: UUID, to addresseeID: UUID) async throws
    func fetchPendingIncoming(for userID: UUID) async throws -> [Connection]
    func acceptRequest(connectionID: UUID, actingUserID: UUID) async throws
    func declineRequest(connectionID: UUID, actingUserID: UUID) async throws
    func fetchAcceptedConnections(involving userID: UUID) async throws -> [Connection]
    func fetchAcceptedConnections(for userIDs: [UUID]) async throws -> [Connection]
    func fetchAllConnections(for userID: UUID) async throws -> [Connection]
    func fetchRelationship(between lhs: UUID, and rhs: UUID) async throws -> Connection?
}

struct ConnectionsService: ConnectionsServicing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func sendConnectionRequest(from requesterID: UUID, to addresseeID: UUID) async throws {
        guard requesterID != addresseeID else {
            throw ConnectionsServiceError.selfRequest
        }

        if try await fetchRelationship(between: requesterID, and: addresseeID) != nil {
            throw ConnectionsServiceError.duplicateRequest
        }

        struct ConnectionInsertPayload: Encodable {
            let requester_id: UUID
            let addressee_id: UUID
            let status: String
        }

        let payload = ConnectionInsertPayload(
            requester_id: requesterID,
            addressee_id: addresseeID,
            status: ConnectionStatus.pending.rawValue
        )

        try await client
            .from("connections")
            .insert(payload)
            .execute()
    }

    func fetchPendingIncoming(for userID: UUID) async throws -> [Connection] {
        try await client
            .from("connections")
            .select()
            .eq("addressee_id", value: userID.uuidString)
            .eq("status", value: ConnectionStatus.pending.rawValue)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func acceptRequest(connectionID: UUID, actingUserID: UUID) async throws {
        struct UpdatePayload: Encodable {
            let status: String
        }

        try await client
            .from("connections")
            .update(UpdatePayload(status: ConnectionStatus.accepted.rawValue))
            .eq("id", value: connectionID.uuidString)
            .eq("addressee_id", value: actingUserID.uuidString)
            .eq("status", value: ConnectionStatus.pending.rawValue)
            .execute()
    }

    func declineRequest(connectionID: UUID, actingUserID: UUID) async throws {
        try await client
            .from("connections")
            .delete()
            .eq("id", value: connectionID.uuidString)
            .eq("addressee_id", value: actingUserID.uuidString)
            .eq("status", value: ConnectionStatus.pending.rawValue)
            .execute()
    }

    func fetchAcceptedConnections(involving userID: UUID) async throws -> [Connection] {
        try await client
            .from("connections")
            .select()
            .eq("status", value: ConnectionStatus.accepted.rawValue)
            .or("requester_id.eq.\(userID.uuidString),addressee_id.eq.\(userID.uuidString)")
            .execute()
            .value
    }

    func fetchAcceptedConnections(for userIDs: [UUID]) async throws -> [Connection] {
        let cleanedIDs = Array(Set(userIDs)).sorted(by: { $0.uuidString < $1.uuidString })
        guard !cleanedIDs.isEmpty else { return [] }

        let idStrings = cleanedIDs.map(\.uuidString)

        let requesterRows: [Connection] = try await client
            .from("connections")
            .select()
            .eq("status", value: ConnectionStatus.accepted.rawValue)
            .`in`("requester_id", values: idStrings)
            .execute()
            .value

        let addresseeRows: [Connection] = try await client
            .from("connections")
            .select()
            .eq("status", value: ConnectionStatus.accepted.rawValue)
            .`in`("addressee_id", values: idStrings)
            .execute()
            .value

        return Array(Dictionary(uniqueKeysWithValues: (requesterRows + addresseeRows).map { ($0.id, $0) }).values)
    }

    func fetchAllConnections(for userID: UUID) async throws -> [Connection] {
        try await client
            .from("connections")
            .select()
            .or("requester_id.eq.\(userID.uuidString),addressee_id.eq.\(userID.uuidString)")
            .execute()
            .value
    }

    func fetchRelationship(between lhs: UUID, and rhs: UUID) async throws -> Connection? {
        let filter = "and(requester_id.eq.\(lhs.uuidString),addressee_id.eq.\(rhs.uuidString)),and(requester_id.eq.\(rhs.uuidString),addressee_id.eq.\(lhs.uuidString))"

        let rows: [Connection] = try await client
            .from("connections")
            .select()
            .or(filter)
            .limit(1)
            .execute()
            .value

        return rows.first
    }
}
