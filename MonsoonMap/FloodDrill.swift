import Foundation

enum FloodStage: String, CaseIterable, Identifiable, Hashable, Sendable {
    case beforeRain, waterRising, routesBlocked

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beforeRain: "Before rain"
        case .waterRising: "Water rising"
        case .routesBlocked: "Routes blocked"
        }
    }

    var explanation: String {
        switch self {
        case .beforeRain: "All roads in this fictional neighbourhood are open."
        case .waterRising: "Water closes the canal underpass in this drill. The map checks which roads are still open."
        case .routesBlocked: "Both ways to the community hall are cut in this drill. The map shows no route."
        }
    }
}

enum MapPlace: String, CaseIterable, Identifiable, Hashable, Sendable {
    case home, underpass, canalJunction, schoolLane, ridge, communityHall

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .underpass: "Canal underpass"
        case .canalJunction: "Canal junction"
        case .schoolLane: "School lane"
        case .ridge: "Ridge road"
        case .communityHall: "Community hall"
        }
    }
}

struct MapRoad: Identifiable, Equatable, Sendable {
    let start: MapPlace
    let end: MapPlace
    let minutes: Int
    var blockedFrom: FloodStage? = nil

    var id: String { "\(start.rawValue)-\(end.rawValue)" }

    func isBlocked(during stage: FloodStage) -> Bool {
        guard let blockedFrom else { return false }
        return FloodStage.allCases.drop(while: { $0 != blockedFrom }).contains(stage)
    }
}

struct DrillRoute: Equatable, Sendable {
    let places: [MapPlace]
    let minutes: Int
}

enum FloodDrill {
    static let roads: [MapRoad] = [
        MapRoad(start: .home, end: .underpass, minutes: 2),
        MapRoad(start: .underpass, end: .canalJunction, minutes: 2, blockedFrom: .waterRising),
        MapRoad(start: .canalJunction, end: .communityHall, minutes: 2),
        MapRoad(start: .home, end: .schoolLane, minutes: 3),
        MapRoad(start: .schoolLane, end: .ridge, minutes: 3),
        MapRoad(start: .ridge, end: .communityHall, minutes: 2, blockedFrom: .routesBlocked)
    ]

    static func route(in stage: FloodStage) -> DrillRoute? {
        let openRoads = roads.filter { $0.minutes > 0 && !$0.isBlocked(during: stage) }
        var candidates = [DrillRoute(places: [.home], minutes: 0)]
        var settled = Set<MapPlace>()

        // With positive weights, the first arrival at a place is its shortest.
        while let index = candidates.indices.min(by: { candidates[$0].minutes < candidates[$1].minutes }) {
            let route = candidates.remove(at: index)
            guard let place = route.places.last, settled.insert(place).inserted else { continue }
            if place == .communityHall { return route }

            for road in openRoads {
                let next: MapPlace
                if road.start == place {
                    next = road.end
                } else if road.end == place {
                    next = road.start
                } else {
                    continue
                }
                if !settled.contains(next) {
                    candidates.append(DrillRoute(places: route.places + [next], minutes: route.minutes + road.minutes))
                }
            }
        }

        return nil
    }
}
