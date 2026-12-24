import Foundation

class Throttler {
    private var timer: Timer?
    private var maxDelayTimer: Timer?
    private let minimumDelay: TimeInterval
    private let maximumDelay: TimeInterval

    init(minimumDelay: TimeInterval, maximumDelay: TimeInterval) {
        self.minimumDelay = minimumDelay
        self.maximumDelay = maximumDelay
    }

    func throttle(_ block: @escaping () -> Void) {
        // Wenn bereits ein Timer läuft, beenden wir ihn
        timer?.invalidate()

        // Neuen Timer erstellen für die Mindestverzögerung
        timer = Timer.scheduledTimer(withTimeInterval: minimumDelay, repeats: false) { _ in
            block()
        }

        // Neuen Timer erstellen für die maximale Verzögerung
        maxDelayTimer?.invalidate()
        maxDelayTimer = Timer.scheduledTimer(withTimeInterval: maximumDelay, repeats: false) { _ in
            // Führe die Funktion aus, wenn der maximale Zeitraum erreicht ist
            block()
        }
    }
}
