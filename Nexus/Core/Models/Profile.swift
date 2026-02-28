import Foundation

struct Profile: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let grade: String
    let school: String
    let avatarURL: String?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case grade
        case school
        case avatarURL = "avatar_url"
        case createdAt = "created_at"
    }
}
