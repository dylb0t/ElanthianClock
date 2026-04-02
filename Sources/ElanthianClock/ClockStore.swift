import SwiftUI
import Combine

@MainActor
final class ClockStore: ObservableObject {
    @Published var anchor: ElanthianAnchor {
        didSet { persistAnchor() }
    }
    @Published var moment: ElanthianMoment

    private var timer: Timer?
    private let anchorKey = "elanthian.anchor.v1"

    init() {
        if
            let data = UserDefaults.standard.data(forKey: anchorKey),
            let decoded = try? JSONDecoder().decode(ElanthianAnchor.self, from: data)
        {
            self.anchor = decoded
        } else {
            self.anchor = .default
        }

        self.moment = ElanthianCalendar.currentMoment(anchor: self.anchor)
        startTimer()
    }

    func resetAnchor() {
        anchor = .default
        refresh()
    }

    func applyAnchor(date: Date, year: Int, dayOfYear: Int, roisaenOfDay: Int) {
        anchor = ElanthianAnchor(earthDate: date, year: year, dayOfYear: dayOfYear, roisaenOfDay: roisaenOfDay)
        refresh()
    }

    func refresh() {
        moment = ElanthianCalendar.currentMoment(anchor: anchor)
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
    }

    private func persistAnchor() {
        if let encoded = try? JSONEncoder().encode(anchor) {
            UserDefaults.standard.set(encoded, forKey: anchorKey)
        }
    }
}
