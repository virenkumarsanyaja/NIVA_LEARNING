import SwiftUI

private struct StoryRound {
    let title: String
    let orderedSteps: [String]
}

struct StorySequencerGameView: View {
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss

    @State private var rounds: [StoryRound] = []
    @State private var currentIndex = 0
    @State private var shuffledSteps: [String] = []
    @State private var chosenOrder: [String] = []
    @State private var feedback: String?
    @State private var score = 0
    @State private var isFinished = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !rounds.isEmpty && !isFinished {
                let round = rounds[currentIndex]

                VStack(spacing: 18) {
                    ProgressView(value: Double(currentIndex + 1), total: Double(rounds.count))
                        .tint(.green)
                        .padding(.horizontal)

                    Text("Story \(currentIndex + 1) of \(rounds.count)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    Text("Put '\(round.title)' in the right order!")
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Chosen sequence preview
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Sequence (\(chosenOrder.count)/\(round.orderedSteps.count))")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)

                        ForEach(round.orderedSteps.indices, id: \.self) { idx in
                            let stepText = idx < chosenOrder.count ? chosenOrder[idx] : "Tap step \(idx + 1) below..."
                            HStack {
                                Text("\(idx + 1).")
                                    .font(.headline)
                                    .foregroundStyle(.green)
                                Text(stepText)
                                    .font(.subheadline)
                                    .foregroundStyle(idx < chosenOrder.count ? .primary : .secondary)
                                Spacer()
                            }
                            .padding(10)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.horizontal)

                    // Shuffled step cards
                    VStack(spacing: 10) {
                        ForEach(shuffledSteps, id: \.self) { step in
                            let isUsed = chosenOrder.contains(step)
                            Button {
                                guard !isUsed else { return }
                                HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
                                chosenOrder.append(step)
                                checkOrder()
                            } label: {
                                Text(step)
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(14)
                                    .background(isUsed ? Color.gray.opacity(0.18) : Color.green.opacity(0.16))
                                    .foregroundStyle(isUsed ? .secondary : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .disabled(isUsed)
                        }
                    }
                    .padding(.horizontal)

                    if let feedback {
                        Text(feedback)
                            .font(.headline)
                            .foregroundStyle(feedback.contains("Great") ? .green : .red)
                    }

                    Button("Reset Order") {
                        chosenOrder = []
                        feedback = nil
                    }
                    .buttonStyle(.glass)

                    Spacer()
                }
                .padding(.top, 12)
            }

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                let stars = max(1, (score * 3) / max(1, rounds.count))
                CelebrationOverlay(
                    title: "Storyteller!",
                    subtitle: "You sequenced \(score) out of \(rounds.count) stories right.",
                    starsEarned: stars,
                    primaryButtonTitle: "Play Again",
                    onPrimary: { setupRounds() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Story Sequencer")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if rounds.isEmpty { setupRounds() }
        }
    }

    private func setupRounds() {
        switch progressStore.profile.selectedGrade {
        case .kg, .class1:
            rounds = [
                StoryRound(title: "How a Plant Grows", orderedSteps: ["🌱 Plant a tiny seed", "💧 Water the soil", "☀️ Give it sunlight", "🌸 A flower blooms!"]),
                StoryRound(title: "Morning Routine", orderedSteps: ["⏰ Wake up in bed", "🪥 Brush your teeth", "🥣 Eat healthy breakfast", "🎒 Go to school"])
            ]
        case .class2, .class3:
            rounds = [
                StoryRound(title: "The Water Cycle", orderedSteps: ["☀️ Sun heats ocean water", "💨 Water rises as vapor", "☁️ Vapor cools into clouds", "🌧️ Rain falls back down"]),
                StoryRound(title: "Butterfly Life Cycle", orderedSteps: ["🥚 Tiny egg on a leaf", "🐛 Hungry caterpillar hatches", "🛡️ Forms a chrysalis", "🦋 Butterfly flies away"])
            ]
        case .class4, .class5:
            rounds = [
                StoryRound(title: "Making Bread", orderedSteps: ["🌾 Harvest wheat grain", "🥣 Mix flour & yeast dough", "🔥 Bake inside a hot oven", "🍞 Slice fresh warm bread"]),
                StoryRound(title: "Digesting Food", orderedSteps: ["🦷 Chew food in mouth", "⬇️ Travels down food pipe", "🧪 Digested in stomach", "⚡️ Nutrients give energy"])
            ]
        }
        currentIndex = 0
        score = 0
        isFinished = false
        prepareRound()
    }

    private func prepareRound() {
        let steps = rounds[currentIndex].orderedSteps
        var mixed = steps.shuffled()
        if mixed == steps && steps.count > 1 {
            mixed.reverse()
        }
        shuffledSteps = mixed
        chosenOrder = []
        feedback = nil
    }

    private func checkOrder() {
        let target = rounds[currentIndex].orderedSteps
        guard chosenOrder.count == target.count else { return }

        if chosenOrder == target {
            score += 1
            feedback = "Great! Perfect sequence!"
            HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                advance()
            }
        } else {
            feedback = "Not quite in order—try again!"
            HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                chosenOrder = []
                feedback = nil
            }
        }
    }

    private func advance() {
        if currentIndex + 1 < rounds.count {
            currentIndex += 1
            prepareRound()
        } else {
            let stars = max(1, (score * 3) / max(1, rounds.count))
            progressStore.recordSession(category: .funGames, correct: score, total: rounds.count, starsEarned: stars)
            isFinished = true
        }
    }
}
