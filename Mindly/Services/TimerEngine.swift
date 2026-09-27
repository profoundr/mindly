import Foundation
import Combine

/// Countdown timer based on an end date, so it stays accurate even if ticks are delayed.
final class TimerEngine: ObservableObject {
    enum State { case idle, running, paused, finished }

    @Published private(set) var state: State = .idle
    @Published private(set) var remaining: TimeInterval = 0
    private(set) var duration: TimeInterval = 0

    private var endDate: Date?
    private var ticker: AnyCancellable?

    var elapsed: TimeInterval { duration - remaining }
    var progress: Double { duration > 0 ? elapsed / duration : 0 }

    func start(duration: TimeInterval) {
        self.duration = duration
        remaining = duration
        resume()
    }

    func resume() {
        guard remaining > 0 else { return }
        endDate = Date().addingTimeInterval(remaining)
        state = .running
        ticker = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] now in self?.tick(now) }
    }

    func pause() {
        guard state == .running else { return }
        tick(Date())
        stopTicking()
        if state == .running { state = .paused }
    }

    /// Ends the session early.
    func stop() {
        if state == .running { tick(Date()) }
        stopTicking()
        state = .finished
    }

    func reset() {
        stopTicking()
        duration = 0
        remaining = 0
        state = .idle
    }

    private func tick(_ now: Date) {
        guard let endDate else { return }
        remaining = max(0, endDate.timeIntervalSince(now))
        if remaining == 0 {
            stopTicking()
            state = .finished
        }
    }

    private func stopTicking() {
        ticker = nil
        endDate = nil
    }
}
