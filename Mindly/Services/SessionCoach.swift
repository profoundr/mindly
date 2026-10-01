import Foundation

struct Recommendation: Equatable {
    var duration: TimeInterval
    var breathPattern: BreathPattern
    var reason: String
}

/// Decides what the next session should look like based on past sessions and feedback.
///
/// `HeuristicCoach` is a simple rule-based stand-in. The plan is to replace it with an
/// on-device model (Core ML, running on the iPhone's Neural Engine) that conforms to
/// this same protocol, so no session data ever has to leave the phone.
protocol SessionCoach {
    func recommendation(for kind: SessionKind, history: [Session]) -> Recommendation
}

struct HeuristicCoach: SessionCoach {
    func recommendation(for kind: SessionKind, history: [Session]) -> Recommendation {
        let recent = history
            .filter { $0.kind == kind }
            .sorted { $0.date > $1.date }

        guard let last = recent.first else {
            return Recommendation(
                duration: kind.defaultDuration,
                breathPattern: .box,
                reason: "Starting gently. Your feedback after each session tunes the next one."
            )
        }

        var duration = last.plannedDuration
        var pattern = last.breathPattern ?? .box
        let reason: String

        let completion = last.plannedDuration > 0 ? last.actualDuration / last.plannedDuration : 1
        if completion < 0.8 {
            duration *= 0.85
            reason = "Your last session ended early, so this one is a little shorter."
        } else {
            switch last.feedback?.difficulty {
            case .tooEasy?:
                duration *= 1.2
                pattern = pattern.scaled(by: 1.15)
                reason = "You found the last one easy. Stepping it up."
            case .tooHard?:
                duration *= 0.85
                pattern = pattern.scaled(by: 0.85)
                reason = "Easing off a little after a tough session."
            case .justRight?, nil:
                if (last.feedback?.rating ?? 0) >= 4 {
                    duration *= 1.05
                    reason = "Going well. A small step longer."
                } else {
                    reason = "Keeping the same pace as last time."
                }
            }
        }

        // Round to 30-second steps, then keep within the allowed range.
        duration = (duration / 30).rounded() * 30
        duration = min(max(duration, kind.durationRange.lowerBound), kind.durationRange.upperBound)

        return Recommendation(duration: duration, breathPattern: pattern.clamped(), reason: reason)
    }
}
