import SwiftUI
import AppKit

@MainActor
final class WidgetWindowController {
    static let shared = WidgetWindowController()

    private var window: NSWindow?

    func toggle(store: ClockStore) {
        if let window {
            if window.isVisible {
                window.orderOut(nil)
            } else {
                window.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
            return
        }

        let content = WidgetView()
            .environmentObject(store)

        let hostingController = NSHostingController(rootView: content)
        let window = NSWindow(contentViewController: hostingController)
        window.title = "Elanthian Clock"
        window.setContentSize(NSSize(width: 320, height: 220))
        window.styleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.center()
        window.makeKeyAndOrderFront(nil)
        self.window = window
    }
}

struct WidgetView: View {
    @EnvironmentObject var store: ClockStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(store.moment.compactText)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .monospacedDigit()

            Text(store.moment.detailedDate)
                .font(.headline)

            Text("\(store.moment.season) • \(store.moment.shortDaypart)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            LabeledContent("Anlas", value: store.moment.anlasName)
            LabeledContent("Andu", value: store.moment.anduName)
            LabeledContent("Days since Victory", value: String(store.moment.totalDaysSinceVictory))

            Spacer()
        }
        .padding(18)
        .frame(minWidth: 280, minHeight: 180)
        .background(.regularMaterial)
    }
}
