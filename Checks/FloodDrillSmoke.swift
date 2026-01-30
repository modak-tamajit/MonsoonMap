@main
struct FloodDrillSmoke {
    static func main() {
        let dry = DrillRoute(places: [.home, .underpass, .canalJunction, .communityHall], minutes: 6)
        let rising = DrillRoute(places: [.home, .schoolLane, .ridge, .communityHall], minutes: 8)
        precondition(FloodStage.allCases == [.beforeRain, .waterRising, .routesBlocked])
        precondition(FloodDrill.route(in: .beforeRain) == dry)
        precondition(FloodDrill.route(in: .waterRising) == rising)
        precondition(FloodDrill.route(in: .routesBlocked) == nil)

        let roads = FloodDrill.roads
        precondition(roads.allSatisfy { $0.minutes > 0 && $0.start != $0.end })
        precondition(Set(roads.map(\.id)).count == roads.count)
        precondition(roads.filter { $0.isBlocked(during: .beforeRain) }.isEmpty)
        precondition(roads.filter { $0.isBlocked(during: .waterRising) }.map(\.start) == [.underpass])
        precondition(roads.filter { $0.isBlocked(during: .routesBlocked) }.map(\.start) == [.underpass, .ridge])

        for stage in FloodStage.allCases {
            guard let route = FloodDrill.route(in: stage) else { continue }
            precondition(route.places.first == .home && route.places.last == .communityHall)
            precondition(Set(route.places).count == route.places.count)
            var total = 0
            for (from, to) in zip(route.places, route.places.dropFirst()) {
                guard let road = roads.first(where: {
                    ($0.start == from && $0.end == to) || ($0.end == from && $0.start == to)
                }) else {
                    preconditionFailure("Each route leg must be on the map.")
                }
                precondition(!road.isBlocked(during: stage))
                total += road.minutes
            }
            precondition(total == route.minutes)
        }
        print("Flood drill smoke checks passed.")
    }
}
