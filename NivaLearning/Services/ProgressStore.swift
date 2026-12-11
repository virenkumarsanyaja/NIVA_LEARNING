import Foundation
import Observation

struct SubjectStats: Codable, Hashable {
    var stars: Int = 0
    var sessions: Int = 0
    var questionsAttempted: Int = 0
    var correctAnswers: Int = 0

    var accuracyPercentage: Int {
        guard questionsAttempted > 0 else { return 0 }
        return Int((Double(correctAnswers) / Double(questionsAttempted) * 100.0).rounded())
    }
}

@Observable
@MainActor
final class ProgressStore {
    var profile: StudentProfile {
        didSet { saveProfile() }
    }
    var totalStars: Int {
        didSet { UserDefaults.standard.set(totalStars, forKey: Keys.totalStars) }
    }
    var sessionsCompleted: Int {
        didSet { UserDefaults.standard.set(sessionsCompleted, forKey: Keys.sessionsCompleted) }
    }
    var categoryStats: [String: SubjectStats] {
        didSet { saveCategoryStats() }
    }
    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }

    private enum Keys {
        static let profile = "niva_student_profile_v1"
        static let totalStars = "niva_total_stars_v1"
        static let sessionsCompleted = "niva_sessions_completed_v1"
        static let categoryStats = "niva_category_stats_v2"
        static let onboarding = "niva_has_onboarded_v1"
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Keys.profile),
           let decoded = try? JSONDecoder().decode(StudentProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = .default
        }

        self.totalStars = UserDefaults.standard.integer(forKey: Keys.totalStars)
        self.sessionsCompleted = UserDefaults.standard.integer(forKey: Keys.sessionsCompleted)
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: Keys.onboarding)

        if let data = UserDefaults.standard.data(forKey: Keys.categoryStats),
           let decoded = try? JSONDecoder().decode([String: SubjectStats].self, from: data) {
            self.categoryStats = decoded
        } else {
            self.categoryStats = [:]
        }

        if profile.autoClassFromAge {
            profile.selectedGrade = GradeLevel.recommended(forAge: profile.age)
        }
    }

    func updateAge(_ newAge: Int) {
        profile.age = newAge
        if profile.autoClassFromAge {
            profile.selectedGrade = GradeLevel.recommended(forAge: newAge)
        }
    }

    /// Auto-increments complexity (Tier 1...3) based on age, class, and earned stars in that subject.
    func complexityTier(for category: LearningCategory) -> Int {
        let earned = stars(for: category)
        let ageBoost = profile.age >= 11 ? 1 : 0
        let progressBoost = earned >= 15 ? 2 : (earned >= 6 ? 1 : 0)
        return min(3, 1 + max(ageBoost, progressBoost))
    }

    func recordSession(category: LearningCategory, correct: Int, total: Int, starsEarned: Int) {
        var current = categoryStats[category.rawValue, default: SubjectStats()]
        current.sessions += 1
        current.questionsAttempted += max(0, total)
        current.correctAnswers += max(0, correct)
        current.stars += max(0, starsEarned)
        categoryStats[category.rawValue] = current

        if starsEarned > 0 {
            totalStars += starsEarned
        }
        sessionsCompleted += 1
    }

    func awardStars(_ count: Int, for category: LearningCategory) {
        recordSession(category: category, correct: count, total: max(1, count), starsEarned: count)
    }

    func stats(for category: LearningCategory) -> SubjectStats {
        categoryStats[category.rawValue, default: SubjectStats()]
    }

    func stars(for category: LearningCategory) -> Int {
        stats(for: category).stars
    }

    var overallAccuracy: Int {
        let attempted = categoryStats.values.reduce(0) { $0 + $1.questionsAttempted }
        let correct = categoryStats.values.reduce(0) { $0 + $1.correctAnswers }
        guard attempted > 0 else { return 0 }
        return Int((Double(correct) / Double(attempted) * 100.0).rounded())
    }

    var strongestCategory: LearningCategory? {
        LearningCategory.allCases
            .filter { stats(for: $0).questionsAttempted > 0 }
            .max { stats(for: $0).accuracyPercentage < stats(for: $1).accuracyPercentage }
    }

    var needsPracticeCategory: LearningCategory? {
        let active = LearningCategory.allCases.filter { stats(for: $0).questionsAttempted > 0 }
        guard active.count >= 2 else { return nil }
        return active.min { stats(for: $0).accuracyPercentage < stats(for: $1).accuracyPercentage }
    }

    func resetProgress() {
        totalStars = 0
        sessionsCompleted = 0
        categoryStats = [:]
    }

    private func saveProfile() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: Keys.profile)
        }
    }

    private func saveCategoryStats() {
        if let data = try? JSONEncoder().encode(categoryStats) {
            UserDefaults.standard.set(data, forKey: Keys.categoryStats)
        }
    }
}
