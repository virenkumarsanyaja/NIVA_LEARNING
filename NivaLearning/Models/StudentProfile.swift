import Foundation

struct StudentProfile: Codable {
    var name: String
    var avatarEmoji: String
    var age: Int
    var selectedGrade: GradeLevel
    var autoClassFromAge: Bool
    var parentalLockEnabled: Bool
    var soundEnabled: Bool
    var hapticsEnabled: Bool

    static let availableAvatars = ["🦁", "🐼", "🦄", "🚀", "🦉", "🦊", "🐸", "🤖"]
    static let supportedAges = Array(4...11)

    static let `default` = StudentProfile(
        name: "Little Explorer",
        avatarEmoji: "🦁",
        age: 5,
        selectedGrade: .kg,
        autoClassFromAge: true,
        parentalLockEnabled: false,
        soundEnabled: true,
        hapticsEnabled: true
    )
}
