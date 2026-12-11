import Foundation

struct QuizQuestion: Identifiable, Hashable {
    let id = UUID()
    let category: LearningCategory
    let grade: GradeLevel
    let prompt: String
    let visualCue: String?
    let options: [String]
    let correctIndex: Int
    let explanation: String

    var correctAnswer: String {
        guard options.indices.contains(correctIndex) else { return "" }
        return options[correctIndex]
    }
}
