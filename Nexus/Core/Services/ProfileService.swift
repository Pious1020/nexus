import Foundation
import Supabase

protocol ProfileServicing: Sendable {
    func fetchProfile(id: UUID) async throws -> Profile?
    func fetchProfiles(ids: [UUID]) async throws -> [Profile]
    func upsertProfile(id: UUID, name: String, grade: String, school: String) async throws
    func searchProfiles(query: String, school: String, excluding userID: UUID) async throws -> [Profile]
}

struct ProfileService: ProfileServicing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func fetchProfile(id: UUID) async throws -> Profile? {
        let rows: [Profile] = try await client
            .from("profiles")
            .select()
            .eq("id", value: id.uuidString)
            .limit(1)
            .execute()
            .value

        return rows.first
    }

    func fetchProfiles(ids: [UUID]) async throws -> [Profile] {
        guard !ids.isEmpty else { return [] }

        let idStrings = Array(Set(ids.map(\.uuidString))).sorted()

        return try await client
            .from("profiles")
            .select()
            .`in`("id", values: idStrings)
            .execute()
            .value
    }

    func upsertProfile(id: UUID, name: String, grade: String, school: String) async throws {
        struct UpsertProfilePayload: Encodable {
            let id: UUID
            let name: String
            let grade: String
            let school: String
        }

        let payload = UpsertProfilePayload(
            id: id,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            grade: grade.trimmingCharacters(in: .whitespacesAndNewlines),
            school: school.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        try await client
            .from("profiles")
            .upsert(payload, onConflict: "id")
            .execute()
    }

    func searchProfiles(query: String, school: String, excluding userID: UUID) async throws -> [Profile] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let escaped = trimmed.replacingOccurrences(of: ",", with: "")

        return try await client
            .from("profiles")
            .select()
            .eq("school", value: school)
            .neq("id", value: userID.uuidString)
            .or("name.ilike.%\(escaped)%,school.ilike.%\(escaped)%")
            .limit(30)
            .execute()
            .value
    }
}
