import SwiftUI

struct PreparednessView: View {
    @AppStorage("preparedness.packedKitItems") private var packedKitItems = 0
    @State private var scenario: CheckInScenario = .together

    private let kitGuidance = URL(string: "https://ncdc.mohfw.gov.in/wp-content/uploads/2024/08/Health-impacts-of-Flood-during-Monsoon-season-2024.pdf#page=11")!
    private let floodGuidance = URL(string: "https://www.nidm.mha.gov.in/PDF/IEC/flood-15.pdf#page=1")!

    private var packedCount: Int {
        KitItem.allCases.filter { packedKitItems & $0.mask != 0 }.count
    }

    var body: some View {
        NavigationStack {
            List {
                kitSection
                rehearsalSection
                officialGuidance
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Prepare")
        }
    }

    private var kitSection: some View {
        Section {
            ProgressView(value: Double(packedCount), total: Double(KitItem.allCases.count)) {
                Text("\(packedCount) of \(KitItem.allCases.count) packed")
                    .font(.subheadline.weight(.semibold))
            }
            .accessibilityLabel("Emergency kit progress")
            .accessibilityValue("\(packedCount) of \(KitItem.allCases.count) items packed")
            .padding(.vertical, 5)

            ForEach(KitItem.allCases) { item in
                Toggle(isOn: packedBinding(for: item)) {
                    Label(item.title, systemImage: item.symbol)
                        .padding(.vertical, 3)
                }
            }
        } header: {
            Text("Emergency kit")
        } footer: {
            Text("Set aside supplies for your household and check them off as you pack. Your checklist is saved on this device.")
        }
    }

    private var rehearsalSection: some View {
        Section {
            Picker("Scenario", selection: $scenario) {
                ForEach(CheckInScenario.allCases) { scenario in
                    Text(scenario.title).tag(scenario)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Label("Practice drill", systemImage: "bubble.left.and.bubble.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tint)
                Text(scenario.message)
                    .font(.body)
                    .textSelection(.enabled)
            }
            .padding(.vertical, 5)

            ShareLink(item: scenario.message) {
                Label("Share practice message", systemImage: "square.and.arrow.up")
                    .frame(minHeight: 44)
            }
            .accessibilityHint("Opens sharing options for this simulated message.")
        } header: {
            Text("Family check-in rehearsal")
        } footer: {
            Text("Agree with your household before sharing a practice message. This rehearsal uses fictional scenarios and never sends a check-in automatically.")
        }
    }

    private var officialGuidance: some View {
        Section {
            Label("Avoid entering floodwater. Follow instructions from local authorities.", systemImage: "exclamationmark.triangle")
                .fixedSize(horizontal: false, vertical: true)
            Link(destination: floodGuidance) {
                Label("Flood safety guidance · NIDM", systemImage: "arrow.up.right")
            }
            Link(destination: kitGuidance) {
                Label("Emergency kit guidance · NCDC", systemImage: "arrow.up.right")
            }
        } header: {
            Text("During a real flood")
        } footer: {
            Text("Sources are from the Government of India. Opening these links requires internet access.")
        }
    }

    private func packedBinding(for item: KitItem) -> Binding<Bool> {
        Binding(
            get: { packedKitItems & item.mask != 0 },
            set: { isPacked in
                if isPacked {
                    packedKitItems |= item.mask
                } else {
                    packedKitItems &= ~item.mask
                }
            }
        )
    }
}

private enum KitItem: Int, CaseIterable, Identifiable {
    case water = 0, food = 1, torch = 2, firstAid = 3, medicines = 4, documents = 5

    var id: Int { rawValue }
    var mask: Int { 1 << rawValue }

    var title: String {
        switch self {
        case .water: "Sealed drinking water"
        case .food: "Shelf-stable food"
        case .torch: "Torch and spare batteries"
        case .firstAid: "First-aid supplies"
        case .medicines: "Essential medicines"
        case .documents: "Documents in a waterproof pouch"
        }
    }

    var symbol: String {
        switch self {
        case .water: "drop"
        case .food: "shippingbox"
        case .torch: "flashlight.on.fill"
        case .firstAid: "cross.case"
        case .medicines: "pills"
        case .documents: "doc"
        }
    }
}

private enum CheckInScenario: String, CaseIterable, Identifiable {
    case together, checkingInLater, awaitingReply

    var id: Self { self }

    var title: String {
        switch self {
        case .together: "Group together"
        case .checkingInLater: "Next check-in planned"
        case .awaitingReply: "Awaiting a reply"
        }
    }

    var message: String {
        let update: String
        switch self {
        case .together:
            update = "In this drill, my group is together and ready for the next practice check-in. Please acknowledge this test message."
        case .checkingInLater:
            update = "In this drill, I'll check in again at the time we agreed on for the exercise."
        case .awaitingReply:
            update = "In this drill, I'm checking whether you received my practice update. Please reply to confirm."
        }
        return "PRACTICE DRILL — this is not a real emergency update.\n\n" + update
    }
}
