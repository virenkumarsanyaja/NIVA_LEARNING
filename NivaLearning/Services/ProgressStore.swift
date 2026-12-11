import Foundation
import Observation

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
    var categoryStars: [String: Int] {
        didSet { saveCategoryStars() }
    }
    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }

    private enum Keys {
        static let profile = "niva_student_profile_v1"
        static let totalStars = "niva_total_stars_v1"
        static let sessionsCompleted = "niva_sessions_completed_v1"
        static let categoryStars = "niva_category_stars_v1"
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

        if let data = UserDefaults.standard.data(forKey: Keys.categoryStars),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            self.categoryStars = decoded
        } else {
            self.categoryStars = [:]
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

    func awardStars(_ count: Int, for category: LearningCategory) {
        guard count > 0 else { return }
        totalStars += count
        sessionsCompleted += 1
        categoryStars[category.rawValue, default: 0] += count
    }

    func stars(for category: LearningCategory) -> Int {
        categoryStars[category.rawValue, default: 0]
    }

    func resetProgress() {
        totalStars = 0
        sessionsCompleted = 0
        categoryStars = [:]
    }

    private func saveProfile() {
        if let data = try? JSONDecoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: Keys.profile)
        }
    }

    private func saveCategoryStars() {
        if let data = try? JSONDecoder().encode(categoryStars) {
            UserDefaults.standard.set(data, forKey: Keys.categoryStars)
        }
    }
}
