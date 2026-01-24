import SwiftUI

struct FloodMapView: View {
    let stage: FloodStage
    let route: DrillRoute?

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                Canvas { context, canvasSize in
                    drawTerrain(in: context, size: canvasSize)
                    drawRoads(in: context, size: canvasSize)
                }
                ForEach(MapPlace.allCases) { place in
                    if let icon = landmarkIcon(place) {
                        Image(systemName: icon)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(MonsoonColor.ink)
                            .frame(width: 32, height: 32)
                            .background(MonsoonColor.card, in: Circle())
                            .overlay { Circle().strokeBorder(MonsoonColor.border, lineWidth: 2) }
                            .position(position(place, in: size))
                    } else {
                        Circle()
                            .fill(MonsoonColor.card)
                            .overlay { Circle().strokeBorder(MonsoonColor.road, lineWidth: 2) }
                            .frame(width: 10, height: 10)
                            .position(position(place, in: size))
                    }
                }
                ForEach(FloodDrill.roads.filter { $0.isBlocked(during: stage) }) { road in
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(MonsoonColor.closed)
                        .frame(width: 23, height: 23)
                        .background(MonsoonColor.card, in: Circle())
                        .overlay { Circle().strokeBorder(MonsoonColor.closed, lineWidth: 1.5) }
                        .position(midpoint(road, in: size))
                }
            }
        }
        .aspectRatio(1.48, contentMode: .fit)
        .background(MonsoonColor.mapLand)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .accessibilityHidden(true)
    }

    private func position(_ place: MapPlace, in size: CGSize) -> CGPoint {
        let point: CGPoint
        switch place {
        case .home: point = CGPoint(x: 0.12, y: 0.60)
        case .underpass: point = CGPoint(x: 0.34, y: 0.76)
        case .canalJunction: point = CGPoint(x: 0.65, y: 0.76)
        case .schoolLane: point = CGPoint(x: 0.36, y: 0.38)
        case .ridge: point = CGPoint(x: 0.66, y: 0.22)
        case .communityHall: point = CGPoint(x: 0.87, y: 0.34)
        }
        return CGPoint(x: size.width * point.x, y: size.height * point.y)
    }

    private func midpoint(_ road: MapRoad, in size: CGSize) -> CGPoint {
        let a = position(road.start, in: size)
        let b = position(road.end, in: size)
        return CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }

    private func landmarkIcon(_ place: MapPlace) -> String? {
        switch place {
        case .home: "house.fill"
        case .underpass: "arrow.down.to.line"
        case .schoolLane: "graduationcap.fill"
        case .communityHall: "building.columns.fill"
        case .canalJunction, .ridge: nil
        }
    }

    private func drawTerrain(in context: GraphicsContext, size: CGSize) {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x * size.width, y: y * size.height)
        }
        let neighborhoods = [
            CGRect(x: 0.07, y: 0.12, width: 0.22, height: 0.25),
            CGRect(x: 0.43, y: 0.37, width: 0.21, height: 0.19),
            CGRect(x: 0.74, y: 0.10, width: 0.20, height: 0.14),
            CGRect(x: 0.79, y: 0.48, width: 0.18, height: 0.19),
            CGRect(x: 0.19, y: 0.46, width: 0.14, height: 0.12)
        ]
        for rect in neighborhoods {
            let field = CGRect(x: rect.minX * size.width, y: rect.minY * size.height,
                               width: rect.width * size.width, height: rect.height * size.height)
            context.fill(Path(roundedRect: field, cornerRadius: 7), with: .color(MonsoonColor.field))
        }

        let width: CGFloat
        switch stage {
        case .beforeRain: width = 0.13
        case .waterRising: width = 0.26
        case .routesBlocked: width = 0.36
        }
        let canal = Path { path in
            path.move(to: point(-0.12, 0.95))
            path.addCurve(to: point(1.12, 0.85),
                          control1: point(0.28, 1.02), control2: point(0.69, 0.74))
        }
        context.stroke(canal, with: .color(MonsoonColor.bank), lineWidth: width * size.height + 2)
        context.stroke(canal, with: .color(MonsoonColor.water), lineWidth: width * size.height)
        context.stroke(canal, with: .color(.white.opacity(0.34)),
                       style: StrokeStyle(lineWidth: 1.5, dash: [8, 10]))

        if stage == .routesBlocked {
            let overflow = Path { path in
                path.move(to: point(0.75, 0.16))
                path.addQuadCurve(to: point(0.82, 0.32), control: point(0.86, 0.20))
                path.addQuadCurve(to: point(0.70, 0.38), control: point(0.78, 0.43))
                path.addQuadCurve(to: point(0.69, 0.23), control: point(0.63, 0.34))
                path.addQuadCurve(to: point(0.75, 0.16), control: point(0.70, 0.18))
                path.closeSubpath()
            }
            context.fill(overflow, with: .color(MonsoonColor.water))
            context.stroke(overflow, with: .color(MonsoonColor.bank), lineWidth: 1)
        }
    }

    private func drawRoads(in context: GraphicsContext, size: CGSize) {
        for road in FloodDrill.roads {
            let blocked = road.isBlocked(during: stage)
            let chosen = routeUses(road)
            let line = Path { path in
                path.move(to: position(road.start, in: size))
                path.addLine(to: position(road.end, in: size))
            }
            context.stroke(line, with: .color(MonsoonColor.card),
                           style: StrokeStyle(lineWidth: chosen ? 11 : 8, lineCap: .round))
            if blocked {
                context.stroke(line, with: .color(MonsoonColor.closed),
                               style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [4, 6]))
            } else {
                context.stroke(line, with: .color(chosen ? MonsoonColor.open : MonsoonColor.road),
                               style: StrokeStyle(lineWidth: chosen ? 6 : 3, lineCap: .round))
            }
        }
    }

    private func routeUses(_ road: MapRoad) -> Bool {
        guard let places = route?.places else { return false }
        return zip(places, places.dropFirst()).contains { segment in
            (segment.0 == road.start && segment.1 == road.end) ||
                (segment.0 == road.end && segment.1 == road.start)
        }
    }
}
