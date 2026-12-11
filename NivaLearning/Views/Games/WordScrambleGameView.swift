import SwiftUI

private struct ScrambleItem {
    let word: String
    let emoji: String
    let hint: String
}

struct WordScrambleGameView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var items: [ScrambleItem] = []
    @State private var currentIndex = 0
    @State private var scrambledLetters: [Character] = []
    @State private var usedIndices: [Int] = []
    @State private var feedbackMessage: String?
    @State private var score = 0
    @State private var isFinished = false

    private var currentGuess: String {
        String(usedIndices.map { scrambledLetters[$0] })
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !items.isEmpty && !isFinished {
                let item = items[currentIndex]
                VStack(spacing: 22) {
                    ProgressView(value: Double(currentIndex + 1), total: Double(items.count))
                        .tint(.orange)
                        .padding(.horizontal)

                    Text("Word \(currentIndex + 1) of \(items.count)")
                        .font(.subheadline.bold())
                        .foregroundColor(.secondary)

                    Text(item.emoji)
                        .font(.system(size: 72))

                    Text("Hint: \(item.hint)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    // Answer slots
                    HStack(spacing: 8) {
                        ForEach(0..<item.word.count, id: \.self) { slot in
                            let char = slot < usedIndices.count ? String(scrambledLetters[usedIndices[slot]]) : ""
                            Text(char)
                                .font(.title2.bold())
                                .frame(width: 44, height: 52)
                                .background(Color(.secondarySystemGroupedBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(char.isEmpty ? Color.gray.opacity(0.3) : Color.orange, lineWidth: 2)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Letter tiles
                    HStack(spacing: 10) {
                        ForEach(scrambledLetters.indices, id: \.self) { idx in
                            let isUsed = usedIndices.contains(idx)
                            Button {
                                guard !isUsed else { return }
                                HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
                                usedIndices.append(idx)
                                checkCompletion()
                            } label: {
                                Text(String(scrambledLetters[idx]))
                                    .font(.title2.bold())
                                    .frame(width: 48, height: 54)
                                    .background(isUsed ? Color.gray.opacity(0.2) : Color.orange)
                                    .foregroundColor(isUsed ? .clear : .white)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .disabled(isUsed)
                        }
                    }
                    .padding(.horizontal)

                    if let feedbackMessage {
                        Text(feedbackMessage)
                            .font(.headline)
                            .foregroundColor(feedbackMessage.contains("Great") ? .green : .red)
                    }

                    HStack(spacing: 16) {
                        Button("Clear") {
                            usedIndices = []
                            feedbackMessage = nil
                        }
                        .buttonStyle(.bordered)

                        Button("Skip") {
                            advance()
                        }
                        .buttonStyle(.bordered)
                    }

                    Spacer()
                }
                .padding(.top, 16)
            }

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                CelebrationOverlay(
                    title: "Word Wizard!",
                    subtitle: "You unscrambled \(score) out of \(items.count) words.",
                    starsEarned: max(1, (score * 3) / max(1, items.count)),
                    primaryButtonTitle: "Play Again",
                    onPrimary: { setupGame() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Word Scramble")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if items.isEmpty { setupGame() }
        }
    }

    private func setupGame() {
        let grade = progressStore.profile.selectedGrade
        switch grade {
        case .kg, .class1:
            items = [
                ScrambleItem(word: "CAT", emoji: "🐱", hint: "A cute pet that meows"),
                ScrambleItem(word: "SUN", emoji: "☀️", hint: "Shines bright in the sky"),
                ScrambleItem(word: "BALL", emoji: "⚽", hint: "You kick or bounce it"),
                ScrambleItem(word: "FISH", emoji: "🐟", hint: "Swims in water")
            ]
        case .class2, .class3:
            items = [
                ScrambleItem(word: "APPLE", emoji: "🍎", hint: "A crunchy red or green fruit"),
                ScrambleItem(word: "TIGER", emoji: "🐯", hint: "A big striped wild cat"),
                ScrambleItem(word: "CLOUD", emoji: "☁️", hint: "Floats in the sky and brings rain"),
                ScrambleItem(word: "TRAIN", emoji: "🚂", hint: "Rides on iron tracks")
            ]
        case .class4, .class5:
            items = [
                ScrambleItem(word: "PLANET", emoji: "🪐", hint: "Orbits around a star"),
                ScrambleItem(word: "OXYGEN", emoji: "🌿", hint: "The gas we breathe to live"),
                ScrambleItem(word: "GALAXY", emoji: "🌌", hint: "Millions of stars together"),
                ScrambleItem(word: "ENERGY", emoji: "⚡️", hint: "Power needed to do work")
            ]
        }
        currentIndex = 0
        score = 0
        isFinished = false
        prepareRound()
    }

    private func prepareRound() {
        let word = items[currentIndex].word
        var chars = Array(word).shuffled()
        if String(chars) == word && word.count > 1 {
            chars.reverse()
        }
        scrambledLetters = chars
        usedIndices = []
        feedbackMessage = nil
    }

    private func checkCompletion() {
        let target = items[currentIndex].word
        guard usedIndices.count == target.count else { return }

        if currentGuess == target {
            score += 1
            feedbackMessage = "Great job! \(target)"
            HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                advance()
            }
        } else {
            feedbackMessage = "Oops! Try again"
            HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                usedIndices = []
                feedbackMessage = nil
            }
        }
    }

    private func advance() {
        if currentIndex + 1 < items.count {
            currentIndex += 1
            prepareRound()
        } else {
            let stars = max(1, (score * 3) / max(1, items.count))
            progressStore.awardStars(stars, for: .funGames)
            isFinished = true
        }
    }
}
