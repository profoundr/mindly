import Foundation

enum BreathPhase {
    case inhale, holdIn, exhale, holdOut

    var label: String {
        switch self {
        case .inhale: return "Breathe in"
        case .holdIn, .holdOut: return "Hold"
        case .exhale: return "Breathe out"
        }
    }
}

/// Seconds spent in each phase of one breath cycle.
struct BreathPattern: Codable, Equatable {
    var inhale: Double
    var holdIn: Double
    var exhale: Double
    var holdOut: Double

    static let box = BreathPattern(inhale: 4, holdIn: 4, exhale: 4, holdOut: 4)

    var cycleLength: Double { inhale + holdIn + exhale + holdOut }

    /// Current phase and how far through it (0...1) at `elapsed` seconds into the session.
    func phase(at elapsed: TimeInterval) -> (phase: BreathPhase, fraction: Double) {
        guard cycleLength > 0 else { return (.inhale, 0) }
        var t = elapsed.truncatingRemainder(dividingBy: cycleLength)
        let phases: [(BreathPhase, Double)] = [(.inhale, inhale), (.holdIn, holdIn), (.exhale, exhale), (.holdOut, holdOut)]
        for (phase, length) in phases where length > 0 {
            if t < length { return (phase, t / length) }
            t -= length
        }
        return (.inhale, 0)
    }

    func scaled(by factor: Double) -> BreathPattern {
        BreathPattern(inhale: inhale * factor, holdIn: holdIn * factor,
                      exhale: exhale * factor, holdOut: holdOut * factor)
    }

    /// Keeps every non-zero phase between 2 and 10 seconds, rounded to half seconds.
    func clamped() -> BreathPattern {
        func c(_ v: Double) -> Double {
            v == 0 ? 0 : (min(max(v, 2), 10) * 2).rounded() / 2
        }
        return BreathPattern(inhale: c(inhale), holdIn: c(holdIn), exhale: c(exhale), holdOut: c(holdOut))
    }

    var summary: String {
        [inhale, holdIn, exhale, holdOut]
            .map { $0.truncatingRemainder(dividingBy: 1) == 0 ? String(Int($0)) : String(format: "%.1f", $0) }
            .joined(separator: "-")
    }
}
