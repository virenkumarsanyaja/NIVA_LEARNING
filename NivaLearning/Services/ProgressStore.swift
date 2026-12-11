import Foundation
import SwiftUI

final class ProgressStore: ObservableObject {
    @Published var profile: StudentProfile {
        didSet { saveProfile() }
    }
    @Published var totalStars: Int {
        didSet { UserDefaults.standard.set(totalStars, forKey: Keys.totalStars) }
    }
    @Published var sessionsCompleted: Int {
        didSet { UserDefaults.standard.set(sessionsCompleted, forKey: Keys.sessionsCompleted) }
    }
    @Published var categoryStars: [String: Int] {
        didSet { saveCategoryStars() }
    }
    @Published var hasCompletedOnboarding: Bool {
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
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: Keys.profile)
        }
    }

    private func saveCategoryStars() {
        if let data = try? JSONEncoder().encode(categoryStars) {
            UserDefaults.standard.set(data, forKey: Keys.categoryStars)
        }
    }
}
