import SwiftUI

enum LearningCategory: String, CaseIterable, Codable, Identifiable {
    case maths = "Maths"
    case english = "English"
    case evs = "EVS"
    case funGames = "Fun Games"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .maths: return "Numbers, Logic & Sums"
        case .english: return "Words, Phonics & Grammar"
        case .evs: return "Nature, Science & World"
        case .funGames: return "Brain Puzzles & Memory"
        }
    }

    var iconName: String {
        switch self {
        case .maths: return "plus.forwardslash.minus"
        case .english: return "textformat.abc"
        case .evs: return "leaf.fill"
        case .funGames: return "brain.head.profile"
        }
    }

    var emoji: String {
        switch self {
        case .maths: return "🔢"
        case .english: return "📚"
        case .evs: return "🌍"
        case .funGames: return "🧠"
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .maths:
            return [Color(red: 0.20, green: 0.52, blue: 0.98), Color(red: 0.36, green: 0.32, blue: 0.94)]
        case .english:
            return [Color(red: 0.96, green: 0.42, blue: 0.38), Color(red: 0.95, green: 0.60, blue: 0.24)]
        case .evs:
            return [Color(red: 0.16, green: 0.72, blue: 0.50), Color(red: 0.08, green: 0.58, blue: 0.62)]
        case .funGames:
            return [Color(red: 0.62, green: 0.34, blue: 0.94), Color(red: 0.88, green: 0.32, blue: 0.68)]
        }
    }
}
