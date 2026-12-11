import SwiftUI

struct QuizView: View {
    let category: LearningCategory
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var questions: [QuizQuestion] = []
    @State private var currentIndex = 0
    @State private var selectedOptionIndex: Int?
    @State private var score = 0
    @State private var isFinished = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !questions.isEmpty && !isFinished {
                let question = questions[currentIndex]

                VStack(spacing: 18) {
                    // Progress & Score Header
                    HStack {
                        Text("\(progressStore.profile.selectedGrade.shortName) • \(category.rawValue)")
                            .font(.subheadline.bold())
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("Score: \(score)/\(questions.count)")
                            .font(.subheadline.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.yellow.opacity(0.22))
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal)

                    ProgressView(value: Double(currentIndex + 1), total: Double(questions.count))
                        .tint(category.gradientColors.first ?? .blue)
                        .padding(.horizontal)

                    // Question Card
                    VStack(spacing: 14) {
                        HStack {
                            Text("Question \(currentIndex + 1) of \(questions.count)")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                            Spacer()
                            Button {
                                SpeechManager.shared.speak(question.prompt, enabled: progressStore.profile.soundEnabled)
                            } label: {
                                Label("Read", systemImage: "speaker.wave.2.fill")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.12))
                                    .foregroundColor(.blue)
                                    .clipShape(Capsule())
                            }
                        }

                        if let visual = question.visualCue, !visual.isEmpty {
                            Text(visual)
                                .font(.system(size: 40))
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 4)
                        }

                        Text(question.prompt)
                            .font(.title3.bold())
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                    .padding(.horizontal)

                    // Answer Options
                    VStack(spacing: 12) {
                        ForEach(question.options.indices, id: \.self) { index in
                            let isSelected = selectedOptionIndex == index
                            let isCorrect = index == question.correctIndex

                            Button {
                                selectAnswer(index)
                            } label: {
                                HStack {
                                    Text(question.options[index])
                                        .font(.headline)
                                        .multilineTextAlignment(.leading)
                                    Spacer()
                                    if selectedOptionIndex != nil {
                                        if isCorrect {
                                            Image(systemName: "checkmark.circle.fill")
                                        } else if isSelected {
                                            Image(systemName: "xmark.circle.fill")
                                        }
                                    }
                                }
                                .padding(.horizontal, 18)
                                .padding(.vertical, 16)
                                .frame(maxWidth: .infinity)
                                .background(optionBackground(isSelected: isSelected, isCorrect: isCorrect))
                                .foregroundColor(selectedOptionIndex != nil && (isSelected || isCorrect) ? .white : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .disabled(selectedOptionIndex != nil)
                        }
                    }
                    .padding(.horizontal)

                    if selectedOptionIndex != nil {
                        VStack(spacing: 12) {
                            Text(question.explanation)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)

                            Button {
                                nextQuestion()
                            } label: {
                                Text(currentIndex + 1 < questions.count ? "Next Question" : "Finish Quiz")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 15)
                                    .background(
                                        LinearGradient(
                                            colors: category.gradientColors,
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .padding(.horizontal)
                        }
                    }

                    Spacer()
                }
                .padding(.top, 12)
            }

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                let stars = max(1, (score * 3) / max(1, questions.count))
                CelebrationOverlay(
                    title: score >= questions.count - 1 ? "Awesome Job!" : "Great Effort!",
                    subtitle: "You answered \(score) out of \(questions.count) questions right in \(category.rawValue).",
                    starsEarned: stars,
                    primaryButtonTitle: "Play Another Round",
                    onPrimary: { loadSession() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if questions.isEmpty { loadSession() }
        }
        .onDisappear {
            SpeechManager.shared.stop()
        }
    }

    private func optionBackground(isSelected: Bool, isCorrect: Bool) -> Color {
        guard selectedOptionIndex != nil else {
            return Color(.secondarySystemGroupedBackground)
        }
        if isCorrect { return .green }
        if isSelected { return .red }
        return Color(.secondarySystemGroupedBackground)
    }

    private func selectAnswer(_ index: Int) {
        guard selectedOptionIndex == nil else { return }
        selectedOptionIndex = index
        let isCorrect = index == questions[currentIndex].correctIndex
        if isCorrect {
            score += 1
            HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
        } else {
            HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
        }
    }

    private func nextQuestion() {
        if currentIndex + 1 < questions.count {
            currentIndex += 1
            selectedOptionIndex = nil
        } else {
            let stars = max(1, (score * 3) / max(1, questions.count))
            progressStore.awardStars(stars, for: category)
            isFinished = true
        }
    }

    private func loadSession() {
        questions = QuestionBank.questions(for: category, grade: progressStore.profile.selectedGrade, count: 6)
        currentIndex = 0
        selectedOptionIndex = nil
        score = 0
        isFinished = false
    }
}
