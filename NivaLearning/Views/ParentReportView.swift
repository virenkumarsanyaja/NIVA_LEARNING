import SwiftUI

struct ParentReportView: View {
    @Environment(ProgressStore.self) private var progressStore

    var body: some View {
        List {
            Section("Overview") {
                HStack {
                    Label("Student", systemImage: "person.fill")
                    Spacer()
                    Text("\(progressStore.profile.avatarEmoji) \(progressStore.profile.name)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Label("Age & Class", systemImage: "graduationcap.fill")
                    Spacer()
                    Text("Age \(progressStore.profile.age) • \(progressStore.profile.selectedGrade.shortName)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Label("Overall Accuracy", systemImage: "target")
                    Spacer()
                    Text("\(progressStore.overallAccuracy)%")
                        .font(.headline)
                        .foregroundStyle(progressStore.overallAccuracy >= 75 ? .green : .orange)
                }
                HStack {
                    Label("Sessions Completed", systemImage: "checkmark.circle.fill")
                    Spacer()
                    Text("\(progressStore.sessionsCompleted)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Label("Total Stars", systemImage: "star.fill")
                    Spacer()
                    Text("\(progressStore.totalStars) ⭐️")
                        .foregroundStyle(.secondary)
                }
            }

            if progressStore.strongestCategory != nil || progressStore.needsPracticeCategory != nil {
                Section("Learning Insights") {
                    if let strong = progressStore.strongestCategory {
                        HStack {
                            Text("🌟 Strongest Subject")
                            Spacer()
                            Text("\(strong.emoji) \(strong.rawValue) (\(progressStore.stats(for: strong).accuracyPercentage)%)")
                                .font(.subheadline.bold())
                                .foregroundStyle(.green)
                        }
                    }
                    if let focus = progressStore.needsPracticeCategory {
                        HStack {
                            Text("🎯 Needs Extra Practice")
                            Spacer()
                            Text("\(focus.emoji) \(focus.rawValue) (\(progressStore.stats(for: focus).accuracyPercentage)%)")
                                .font(.subheadline.bold())
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }

            Section("Subject Breakdown") {
                ForEach(LearningCategory.allCases) { category in
                    let stat = progressStore.stats(for: category)
                    let tier = progressStore.complexityTier(for: category)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("\(category.emoji) \(category.rawValue)")
                                .font(.headline)
                            Spacer()
                            Text("Lv \(tier) • \(stat.stars) ⭐️")
                                .font(.caption.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.secondary.opacity(0.14))
                                .clipShape(Capsule())
                        }

                        if stat.questionsAttempted > 0 {
                            ProgressView(value: Double(stat.correctAnswers), total: Double(stat.questionsAttempted))
                                .tint(category.gradientColors.first ?? .blue)

                            HStack {
                                Text("Accuracy: \(stat.accuracyPercentage)% (\(stat.correctAnswers)/\(stat.questionsAttempted))")
                                Spacer()
                                Text("Sessions: \(stat.sessions)")
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        } else {
                            Text("No sessions played yet.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Parent Progress Report")
        .navigationBarTitleDisplayMode(.inline)
    }
}
