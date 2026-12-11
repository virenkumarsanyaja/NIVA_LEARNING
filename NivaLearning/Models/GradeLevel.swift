import Foundation

enum GradeLevel: Int, CaseIterable, Codable, Identifiable {
    case kg = 0
    case class1 = 1
    case class2 = 2
    case class3 = 3
    case class4 = 4
    case class5 = 5

    var id: Int { rawValue }

    var shortName: String {
        switch self {
        case .kg: return "KG"
        case .class1: return "Class 1"
        case .class2: return "Class 2"
        case .class3: return "Class 3"
        case .class4: return "Class 4"
        case .class5: return "Class 5"
        }
    }

    var badgeTitle: String {
        switch self {
        case .kg: return "Kindergarten (4-5 yrs)"
        case .class1: return "Class 1 (6 yrs)"
        case .class2: return "Class 2 (7 yrs)"
        case .class3: return "Class 3 (8 yrs)"
        case .class4: return "Class 4 (9 yrs)"
        case .class5: return "Class 5 (10-11 yrs)"
        }
    }

    var emoji: String {
        switch self {
        case .kg: return "🧸"
        case .class1: return "🌱"
        case .class2: return "🚀"
        case .class3: return "🦉"
        case .class4: return "🔬"
        case .class5: return "🏆"
        }
    }

    static func recommended(forAge age: Int) -> GradeLevel {
        switch age {
        case ...5: return .kg
        case 6: return .class1
        case 7: return .class2
        case 8: return .class3
        case 9: return .class4
        default: return .class5
        }
    }
}
