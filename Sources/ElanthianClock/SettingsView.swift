import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: ClockStore

    @State private var earthDate: Date = .now
    @State private var yearText = ""
    @State private var dayOfYearText = ""
    @State private var roisaenText = ""

    var body: some View {
        Form {
            Section("Anchor") {
                Text("Enter a real-world timestamp and the matching Elanthian date/time from an in-game TIME check.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                DatePicker("Earth date/time", selection: $earthDate)
                TextField("Elanthian year", text: $yearText)
                TextField("Elanthian day of year (0-399)", text: $dayOfYearText)
                TextField("Roisaen of day (0-359)", text: $roisaenText)

                HStack {
                    Button("Apply") {
                        guard
                            let year = Int(yearText),
                            let dayOfYear = Int(dayOfYearText),
                            let roisaen = Int(roisaenText),
                            (0..<400).contains(dayOfYear),
                            (0..<360).contains(roisaen)
                        else { return }

                        store.applyAnchor(date: earthDate, year: year, dayOfYear: dayOfYear, roisaenOfDay: roisaen)
                    }

                    Button("Use Default") {
                        store.resetAnchor()
                        syncFromStore()
                    }
                }
            }

            Section("Current calculated output") {
                Text(store.moment.detailedDate)
                Text(store.moment.detailedTime)
                Text(store.moment.longDaypart)
                Text("Season: \(store.moment.season)")
                Text("Days since Victory: \(store.moment.totalDaysSinceVictory)")
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 520, height: 420)
        .onAppear(perform: syncFromStore)
    }

    private func syncFromStore() {
        earthDate = store.anchor.earthDate
        yearText = String(store.anchor.year)
        dayOfYearText = String(store.anchor.dayOfYear)
        roisaenText = String(store.anchor.roisaenOfDay)
    }
}
