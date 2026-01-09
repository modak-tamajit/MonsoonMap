import SwiftUI

@main
struct MonsoonMapApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                NavigationStack {
                    DrillHome()
                }
                .tabItem { Label("Drill", systemImage: "map") }

                PreparednessView()
                    .tabItem { Label("Prepare", systemImage: "checklist") }
            }
            .tint(MonsoonColor.tint)
        }
    }
}

private struct DrillHome: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AccessibilityFocusState private var stageFocused: Bool
    @State private var stage: FloodStage = .beforeRain
    @State private var showAbout = false

    private var route: DrillRoute? { FloodDrill.route(in: stage) }
    private var closedRoads: [MapRoad] { FloodDrill.roads.filter { $0.isBlocked(during: stage) } }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    stages.id("stages")
                    if typeSize.isAccessibilitySize {
                        stackedDrill {
                            advance(with: proxy)
                        }
                    } else {
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .top, spacing: 18) {
                                mapCard.frame(minWidth: 370)
                                VStack(alignment: .leading, spacing: 12) {
                                    routeCard
                                    advanceButton { advance(with: proxy) }
                                }
                                .frame(width: 320)
                            }
                            stackedDrill {
                                advance(with: proxy)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 22)
                .frame(maxWidth: 980)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(MonsoonColor.ink)
        .background(MonsoonColor.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAbout) { about }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 8) {
                Label("Fictional practice drill", systemImage: "cloud.rain")
                    .font(.subheadline.weight(.semibold))
                    .padding(.top, 10)
                Spacer(minLength: 0)
                Button {
                    showAbout = true
                } label: {
                    Image(systemName: "info")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                        .background(.black.opacity(0.46), in: Circle())
                        .overlay { Circle().strokeBorder(.white.opacity(0.4)) }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("About this drill")
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Monsoon Map")
                    .font(.system(.largeTitle, design: .serif, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text("Watch what changes when the usual road floods.")
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 350, alignment: .leading)
        }
        .padding(20)
        .frame(minHeight: 178)
        .foregroundStyle(.white)
        .background {
            GeometryReader { proxy in
                Image("MonsoonHero")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
            }
            .background(MonsoonColor.hero)
            .overlay {
                LinearGradient(colors: [.black.opacity(0.64), .black.opacity(0.22)],
                               startPoint: .leading, endPoint: .trailing)
            }
            .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 25))
    }

    private var stages: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Rain scenario")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($stageFocused)
            if typeSize.isAccessibilitySize {
                stagePicker
                    .pickerStyle(.menu)
                    .frame(minHeight: 44)
            } else {
                stagePicker.pickerStyle(.segmented)
            }
            Text(stage.explanation)
                .font(.subheadline)
                .foregroundStyle(MonsoonColor.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var stagePicker: some View {
        Picker("Rain scenario", selection: $stage) {
            ForEach(FloodStage.allCases) { option in
                Text(option.title).tag(option)
            }
        }
    }

    private var mapCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Kesar Lane")
                .font(.system(.title2, design: .serif, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            FloodMapView(stage: stage, route: route)
            VStack(alignment: .leading, spacing: 6) {
                Label("Home", systemImage: "house")
                    .foregroundStyle(MonsoonColor.secondary)
                Label("Community hall", systemImage: "building.columns")
                    .foregroundStyle(MonsoonColor.secondary)
                Label("Open route in this drill", systemImage: "line.diagonal")
                    .foregroundStyle(MonsoonColor.open)
                Label("Closed road", systemImage: "xmark.circle")
                    .foregroundStyle(MonsoonColor.closed)
            }
            .font(.subheadline)
            .accessibilityHidden(true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MonsoonColor.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(MonsoonColor.border) }
    }

    private var routeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let route {
                Label(stage == .beforeRain ? "Canal route open" : "School lane detour open",
                      systemImage: "arrow.triangle.turn.up.right.diamond")
                    .foregroundStyle(MonsoonColor.open)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(route.places.map(\.title).joined(separator: " → "))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(route.places.map(\.title).joined(separator: ", then ")))
                Text("\(route.minutes) minutes in this model")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(MonsoonColor.secondary)
            } else {
                Label("No route in this drill", systemImage: "xmark.octagon")
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(MonsoonColor.closed)
                    .accessibilityAddTraits(.isHeader)
                Text("Both routes to the community hall have a closure. The map leaves the route blank.")
                Text("In a real flood, avoid entering floodwater and follow local authorities’ instructions.")
                    .font(.subheadline)
                    .foregroundStyle(MonsoonColor.secondary)
            }

            if !closedRoads.isEmpty {
                Divider()
                ForEach(closedRoads) { road in
                    Label("\(road.start.title) to \(road.end.title) closed", systemImage: "xmark.circle")
                        .font(.subheadline)
                        .foregroundStyle(MonsoonColor.closed)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(route == nil ? MonsoonColor.closedWash : MonsoonColor.openWash,
                    in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .contain)
    }

    private func stackedDrill(next: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            mapCard
            routeCard
            advanceButton(action: next)
        }
    }

    private func advanceButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(nextLabel, systemImage: stage == .routesBlocked ? "arrow.counterclockwise" : "arrow.right")
        }
        .buttonStyle(MonsoonAction())
    }

    private var nextLabel: String {
        switch stage {
        case .beforeRain: "Raise the water"
        case .waterRising: "Test the final road closure"
        case .routesBlocked: "Replay the drill"
        }
    }

    private func advance(with proxy: ScrollViewProxy) {
        switch stage {
        case .beforeRain: stage = .waterRising
        case .waterRising: stage = .routesBlocked
        case .routesBlocked: stage = .beforeRain
        }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.26)) {
            proxy.scrollTo("stages", anchor: .top)
        }
        stageFocused = true
    }

    private var about: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Practise before the rain")
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                    Text("Change the rain scenario and see how closing a road affects the trip to the community hall. Try the kit checklist and family check-in in Prepare.")
                    Text("Kesar Lane, its roads, water levels and travel times are fictional. This map cannot show conditions during a real emergency. Find official flood guidance in Prepare.")
                        .foregroundStyle(MonsoonColor.secondary)
                }
                .padding(24)
                .frame(maxWidth: 580, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .foregroundStyle(MonsoonColor.ink)
            .background(MonsoonColor.paper.ignoresSafeArea())
            .navigationTitle("About this drill")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showAbout = false }
                }
            }
        }
    }
}
