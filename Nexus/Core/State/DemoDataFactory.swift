import Foundation

struct DemoSnapshot {
    let currentUserID: UUID
    let currentProfile: Profile
    let profiles: [Profile]
    let allConnections: [Connection]

    var acceptedConnections: [Connection] {
        allConnections.filter { $0.status == .accepted }
    }

    var pendingIncoming: [Connection] {
        allConnections.filter { $0.status == .pending && $0.addresseeID == currentUserID }
    }
}

enum DemoDataFactory {
    static func makeSnapshot(currentUserID: UUID, currentProfile: Profile) -> DemoSnapshot {
        let lena = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
        let noah = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!
        let zoe = UUID(uuidString: "44444444-4444-4444-4444-444444444444")!
        let maya = UUID(uuidString: "55555555-5555-5555-5555-555555555555")!
        let eli = UUID(uuidString: "66666666-6666-6666-6666-666666666666")!
        let ava = UUID(uuidString: "77777777-7777-7777-7777-777777777777")!
        let kai = UUID(uuidString: "88888888-8888-8888-8888-888888888888")!

        let classmates: [Profile] = [
            Profile(id: lena, name: "Lena Ortiz", grade: "11", school: currentProfile.school, avatarURL: nil, createdAt: nil),
            Profile(id: noah, name: "Noah Kim", grade: "11", school: currentProfile.school, avatarURL: nil, createdAt: nil),
            Profile(id: zoe, name: "Zoe Harper", grade: "12", school: currentProfile.school, avatarURL: nil, createdAt: nil),
            Profile(id: maya, name: "Maya Chen", grade: "10", school: currentProfile.school, avatarURL: nil, createdAt: nil),
            Profile(id: eli, name: "Eli Brooks", grade: "12", school: currentProfile.school, avatarURL: nil, createdAt: nil),
            Profile(id: ava, name: "Ava Quinn", grade: "11", school: currentProfile.school, avatarURL: nil, createdAt: nil),
            Profile(id: kai, name: "Kai Patel", grade: "10", school: currentProfile.school, avatarURL: nil, createdAt: nil)
        ]

        let accepted: [Connection] = [
            Connection(id: UUID(), requesterID: currentUserID, addresseeID: lena, status: .accepted, createdAt: Date().addingTimeInterval(-3_200)),
            Connection(id: UUID(), requesterID: currentUserID, addresseeID: noah, status: .accepted, createdAt: Date().addingTimeInterval(-2_800)),
            Connection(id: UUID(), requesterID: currentUserID, addresseeID: zoe, status: .accepted, createdAt: Date().addingTimeInterval(-2_300)),
            Connection(id: UUID(), requesterID: lena, addresseeID: maya, status: .accepted, createdAt: Date().addingTimeInterval(-1_600)),
            Connection(id: UUID(), requesterID: noah, addresseeID: eli, status: .accepted, createdAt: Date().addingTimeInterval(-1_200))
        ]

        let pending: [Connection] = [
            Connection(id: UUID(), requesterID: ava, addresseeID: currentUserID, status: .pending, createdAt: Date().addingTimeInterval(-420)),
            Connection(id: UUID(), requesterID: currentUserID, addresseeID: kai, status: .pending, createdAt: Date().addingTimeInterval(-180))
        ]

        return DemoSnapshot(
            currentUserID: currentUserID,
            currentProfile: currentProfile,
            profiles: [currentProfile] + classmates,
            allConnections: accepted + pending
        )
    }
}
