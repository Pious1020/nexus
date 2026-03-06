import CoreGraphics
import Foundation

enum GraphLayoutEngine {
    static func makeGraph(
        currentUserID: UUID,
        profilesByID: [UUID: Profile],
        acceptedConnections: [Connection]
    ) -> (nodes: [GraphNode], edges: [GraphEdge]) {
        guard let currentProfile = profilesByID[currentUserID] else {
            return ([], [])
        }

        let adjacency = buildAdjacency(connections: acceptedConnections)

        let firstDegree = Array(adjacency[currentUserID] ?? [])
            .sorted(by: { sortKey(for: $0, in: profilesByID) < sortKey(for: $1, in: profilesByID) })

        var nodes: [GraphNode] = [
            GraphNode(id: currentUserID, profile: currentProfile, degree: .center, position: .zero)
        ]

        var includedIDs: Set<UUID> = [currentUserID]
        var firstDegreeAngles: [UUID: Double] = [:]

        let firstRadius: CGFloat = 145
        let outerRadius: CGFloat = 270

        if !firstDegree.isEmpty {
            let firstCount = Double(firstDegree.count)
            for (index, id) in firstDegree.enumerated() {
                guard let profile = profilesByID[id] else { continue }

                let angle = (2.0 * Double.pi / firstCount) * Double(index)
                let position = CGPoint(
                    x: firstRadius * CGFloat(cos(angle)),
                    y: firstRadius * CGFloat(sin(angle))
                )

                firstDegreeAngles[id] = angle
                nodes.append(GraphNode(id: id, profile: profile, degree: .first, position: position))
                includedIDs.insert(id)
            }
        }

        var placedSecond: Set<UUID> = []
        for firstID in firstDegree {
            let localSecond = Array(adjacency[firstID] ?? [])
                .filter { $0 != currentUserID && !firstDegree.contains($0) }
                .sorted(by: { sortKey(for: $0, in: profilesByID) < sortKey(for: $1, in: profilesByID) })

            guard !localSecond.isEmpty else { continue }

            let baseAngle = firstDegreeAngles[firstID] ?? 0
            let spread = min(Double.pi / 3.0, Double(localSecond.count) * 0.22)

            for (idx, secondID) in localSecond.enumerated() {
                guard !placedSecond.contains(secondID), let profile = profilesByID[secondID] else { continue }

                let fraction = localSecond.count == 1 ? 0.5 : Double(idx) / Double(localSecond.count - 1)
                let angle = (baseAngle - spread / 2.0) + fraction * spread

                let position = CGPoint(
                    x: outerRadius * CGFloat(cos(angle)),
                    y: outerRadius * CGFloat(sin(angle))
                )

                nodes.append(GraphNode(id: secondID, profile: profile, degree: .second, position: position))
                includedIDs.insert(secondID)
                placedSecond.insert(secondID)
            }
        }

        let fallbackSecond = Array(
            Set(acceptedConnections.flatMap { [$0.requesterID, $0.addresseeID] })
        )
        .filter { !includedIDs.contains($0) }
        .sorted(by: { sortKey(for: $0, in: profilesByID) < sortKey(for: $1, in: profilesByID) })

        if !fallbackSecond.isEmpty {
            let count = Double(fallbackSecond.count)
            for (index, id) in fallbackSecond.enumerated() {
                guard let profile = profilesByID[id] else { continue }

                let angle = (2.0 * Double.pi / count) * Double(index)
                let radius = outerRadius + 40
                let position = CGPoint(
                    x: radius * CGFloat(cos(angle)),
                    y: radius * CGFloat(sin(angle))
                )

                nodes.append(GraphNode(id: id, profile: profile, degree: .second, position: position))
                includedIDs.insert(id)
            }
        }

        let edges = acceptedConnections
            .filter { includedIDs.contains($0.requesterID) && includedIDs.contains($0.addresseeID) }
            .map { GraphEdge(fromID: $0.requesterID, toID: $0.addresseeID) }

        let dedupedEdges = Array(Set(edges)).sorted(by: { $0.id < $1.id })
        let orderedNodes = nodes.sorted { lhs, rhs in
            if lhs.degree != rhs.degree { return lhs.degree.rawValue < rhs.degree.rawValue }
            return lhs.profile.name.localizedCaseInsensitiveCompare(rhs.profile.name) == .orderedAscending
        }

        return (orderedNodes, dedupedEdges)
    }

    static func buildAdjacency(connections: [Connection]) -> [UUID: Set<UUID>] {
        var adjacency: [UUID: Set<UUID>] = [:]

        for connection in connections where connection.status == .accepted {
            adjacency[connection.requesterID, default: []].insert(connection.addresseeID)
            adjacency[connection.addresseeID, default: []].insert(connection.requesterID)
        }

        return adjacency
    }

    static func mutualConnectionsCount(adjacency: [UUID: Set<UUID>], lhs: UUID, rhs: UUID) -> Int {
        let lhsSet = adjacency[lhs] ?? []
        let rhsSet = adjacency[rhs] ?? []
        return lhsSet.intersection(rhsSet).count
    }

    private static func sortKey(for id: UUID, in map: [UUID: Profile]) -> String {
        map[id]?.name.lowercased() ?? id.uuidString
    }
}
