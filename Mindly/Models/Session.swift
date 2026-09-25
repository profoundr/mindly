import Foundation

enum SessionKind: String, Codable, CaseIterable, Identifiable {
    case meditation
    case breathing

    var id: String { rawValue }

    var title: String {
        switch self {
        case .meditation: return "Meditate"
        case .breathing: return "Breathe"
        }
    }

    var systemImage: String {
        switch self {
        case .meditation: return "leaf"
        case .breathing: return "wind"
        }
    }

    /// Length of the very first session, before there is any feedback.
    var defaultDuration: TimeInterval {
        switch self {
        case .meditation: return 5 * 60
        case .breathing: return 3 * 60
        }
    }

    var durationRange: ClosedRange<TimeInterval> {
        switch self {
        case .meditation: return 60...(60 * 60)
        case .breathing: return 60...(20 * 60)
        }
    }
}

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case tooEasy
    case justRight
    case tooHard

    var id: String { rawValue }

    var label: String {
        switch self {
        case .tooEasy: return "Too easy"
        case .justRight: return "Just right"
        case .tooHard: return "Too hard"
        }
    }
}

struct Feedback: Codable, Equatable {
    /// 1...5
    var rating: Int
    var difficulty: Difficulty
    var note: String
}

struct Session: Codable, Identifiable, Equatable {
    var id = UUID()
    var kind: SessionKind
    var date: Date
    var plannedDuration: TimeInterval
    var actualDuration: TimeInterval
    var breathPattern: BreathPattern?
    var feedback: Feedback?
}
