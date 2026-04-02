import SwiftUI
import AppKit

@main
struct ElanthianClockApp: App {
    @StateObject private var store = ClockStore()

    var body: some Scene {
        MenuBarExtra {
            VStack(alignment: .leading, spacing: 10) {
                Text(store.moment.compactText)
                    .font(.title3)
                    .monospacedDigit()
                Text(store.moment.detailedDate)
                    .font(.headline)
                Text("\(store.moment.season) • \(store.moment.shortDaypart)")
                    .foregroundStyle(.secondary)
                Divider()
                Button("Open Widget") {
                    WidgetWindowController.shared.toggle(store: store)
                }
                Button("Refresh") {
                    store.refresh()
                }
                Divider()
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(12)
        } label: {
            Text(store.moment.compactText)
                .monospacedDigit()
        }

        Window("Elanthian Clock", id: "main") {
            WidgetView()
                .environmentObject(store)
        }
        .defaultSize(width: 360, height: 240)

        Settings {
            SettingsView()
                .environmentObject(store)
        }
    }
}
