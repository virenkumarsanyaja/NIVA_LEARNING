import Foundation

struct StudentProfile: Codable {
    var name: String
    var avatarEmoji: String
    var selectedGrade: GradeLevel
    var soundEnabled: Bool
    var hapticsEnabled: Bool

    static let availableAvatars = ["🦁", "🐼", "🦄", "🚀", "🦉", "🦊", "🐸", "🤖"]

    static let `default` = StudentProfile(
        name: "Little Explorer",
        avatarEmoji: "🦁",
        selectedGrade: .kg,
        soundEnabled: true,
        hapticsEnabled: true
    )
}
