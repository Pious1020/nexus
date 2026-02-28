import Foundation

struct Connection: Codable, Identifiable, Hashable {
    let id: UUID
    let requesterID: UUID
    let addresseeID: UUID
    let status: ConnectionStatus
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case requesterID = "requester_id"
        case addresseeID = "addressee_id"
        case status
        case createdAt = "created_at"
    }

    func otherUserID(comparedTo userID: UUID) -> UUID? {
        if requesterID == userID { return addresseeID }
        if addresseeID == userID { return requesterID }
        return nil
    }
}
