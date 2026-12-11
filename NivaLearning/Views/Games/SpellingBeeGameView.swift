import SwiftUI

private struct SpellingItem {
    let word: String
    let emoji: String
    let clue: String
}

struct SpellingBeeGameView: View {
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss

    @State private var items: [SpellingItem] = []
    @State private var currentIndex = 0
    @State private var letterPool: [Character] = []
    @State private var pickedIndices: [Int] = []
    @State private var feedback: String?
    @State private var score = 0
    @State private var isFinished = false

    private var currentWord: String {
        String(pickedIndices.map { letterPool[$0] })
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !items.isEmpty && !isFinished {
                let item = items[currentIndex]

                VStack(spacing: 20) {
                    ProgressView(value: Double(currentIndex + 1), total: Double(items.count))
                        .tint(.yellow)
                        .padding(.horizontal)

                    Text("Word \(currentIndex + 1) of \(items.count)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    VStack(spacing: 12) {
                        Text(item.emoji)
                            .font(.system(size: 64))
                        Text(item.clue)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        Button {
                            SpeechManager.shared.speak("Spell \(item.word.lowercased())", enabled: progressStore.profile.soundEnabled)
                        } label: {
                            Label("Hear Word", systemImage: "speaker.wave.2.fill")
                                .font(.headline)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.orange)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .padding(.horizontal)

                    // Spelling boxes
                    HStack(spacing: 8) {
                        ForEach(0..<item.word.count, id: \.self) { idx in
                            let ch = idx < pickedIndices.count ? String(letterPool[pickedIndices[idx]]) : ""
                            Text(ch)
                                .font(.title2.bold())
                                .frame(width: 42, height: 50)
                                .background(Color(.secondarySystemGroupedBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(ch.isEmpty ? Color.gray.opacity(0.3) : Color.orange, lineWidth: 2)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Letter Pool
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
                        ForEach(letterPool.indices, id: \.self) { idx in
                            let isPicked = pickedIndices.contains(idx)
                            Button {
                                guard !isPicked else { return }
                                HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
                                pickedIndices.append(idx)
                                checkWord()
                            } label: {
                                Text(String(letterPool[idx]))
                                    .font(.title2.bold())
                                    .frame(maxWidth: .infinity, minHeight: 54)
                                    .background(isPicked ? Color.gray.opacity(0.2) : Color.yellow.opacity(0.85))
                                    .foregroundStyle(isPicked ? .clear : .black)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .disabled(isPicked)
                        }
                    }
                    .padding(.horizontal)

                    if let feedback {
                        Text(feedback)
                            .font(.headline)
                            .foregroundStyle(feedback.contains("Correct") ? .green : .red)
                    }

                    HStack(spacing: 14) {
                        Button("Clear") {
                            pickedIndices = []
                            feedback = nil
                        }
                        .buttonStyle(.glass)

                        Button("Skip") {
                            advance()
                        }
                        .buttonStyle(.glass)
                    }

                    Spacer()
                }
                .padding(.top, 12)
            }

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                let stars = max(1, (score * 3) / max(1, items.count))
                CelebrationOverlay(
                    title: "Spelling Bee Star!",
                    subtitle: "You spelled \(score) out of \(items.count) words correctly.",
                    starsEarned: stars,
                    primaryButtonTitle: "Play Again",
                    onPrimary: { setupGame() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Spelling Bee Audio")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if items.isEmpty { setupGame() }
        }
        .onDisappear {
            SpeechManager.shared.stop()
        }
    }

    private func setupGame() {
        switch progressStore.profile.selectedGrade {
        case .kg, .class1:
            items = [
                SpellingItem(word: "BIRD", emoji: "🐦", clue: "An animal with wings and feathers"),
                SpellingItem(word: "TREE", emoji: "🌳", clue: "A tall plant with a trunk and leaves"),
                SpellingItem(word: "MILK", emoji: "🥛", clue: "A healthy white drink"),
                SpellingItem(word: "STAR", emoji: "⭐️", clue: "Shines in the night sky")
            ]
        case .class2, .class3:
            items = [
                SpellingItem(word: "RIVER", emoji: "🏞️", clue: "Flowing water on land"),
                SpellingItem(word: "OCEAN", emoji: "🌊", clue: "A huge body of salty water"),
                SpellingItem(word: "BRAIN", emoji: "🧠", clue: "Helps you think and remember"),
                SpellingItem(word: "PLANT", emoji: "🪴", clue: "Grows from a seed in soil")
            ]
        case .class4, .class5:
            items = [
                SpellingItem(word: "PLANET", emoji: "🪐", clue: "Orbits around the Sun"),
                SpellingItem(word: "FOREST", emoji: "🌲", clue: "A large area full of trees"),
                SpellingItem(word: "BRIDGE", emoji: "🌉", clue: "Helps cross over a river"),
                SpellingItem(word: "ROCKET", emoji: "🚀", clue: "Flies astronauts into space")
            ]
        }
        currentIndex = 0
        score = 0
        isFinished = false
        prepareRound()
    }

    private func prepareRound() {
        let word = items[currentIndex].word
        let extra = "AEIOURSTLN".filter { !word.contains($0) }.prefix(2)
        letterPool = Array(word + extra).shuffled()
        pickedIndices = []
        feedback = nil
        SpeechManager.shared.speak("Spell \(word.lowercased())", enabled: progressStore.profile.soundEnabled)
    }

    private func checkWord() {
        let target = items[currentIndex].word
        guard pickedIndices.count == target.count else { return }

        if currentWord == target {
            score += 1
            feedback = "Correct! \(target)"
            HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                advance()
            }
        } else {
            feedback = "Try listening again!"
            HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                pickedIndices = []
                feedback = nil
            }
        }
    }

    private func advance() {
        if currentIndex + 1 < items.count {
            currentIndex += 1
            prepareRound()
        } else {
            let stars = max(1, (score * 3) / max(1, items.count))
            progressStore.recordSession(category: .funGames, correct: score, total: items.count, starsEarned: stars)
            isFinished = true
        }
    }
}
