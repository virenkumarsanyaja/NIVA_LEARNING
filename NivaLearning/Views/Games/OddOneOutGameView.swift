import SwiftUI

private struct OddOneItem {
    let prompt: String
    let choices: [String]
    let oddIndex: Int
    let reason: String
}

struct OddOneOutGameView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var rounds: [OddOneItem] = []
    @State private var currentIndex = 0
    @State private var selectedIndex: Int?
    @State private var score = 0
    @State private var isFinished = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !rounds.isEmpty && !isFinished {
                let item = rounds[currentIndex]
                VStack(spacing: 22) {
                    ProgressView(value: Double(currentIndex + 1), total: Double(rounds.count))
                        .tint(.teal)
                        .padding(.horizontal)

                    Text("Round \(currentIndex + 1) of \(rounds.count)")
                        .font(.subheadline.bold())
                        .foregroundColor(.secondary)

                    Text(item.prompt)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(item.choices.indices, id: \.self) { idx in
                            let isChosen = selectedIndex == idx
                            let isOdd = idx == item.oddIndex
                            Button {
                                guard selectedIndex == nil else { return }
                                selectedIndex = idx
                                if isOdd {
                                    score += 1
                                    HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
                                } else {
                                    HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
                                }
                            } label: {
                                Text(item.choices[idx])
                                    .font(.headline)
                                    .multilineTextAlignment(.center)
                                    .padding(10)
                                    .frame(maxWidth: .infinity, minHeight: 88)
                                    .background(cardColor(isChosen: isChosen, isOdd: isOdd))
                                    .foregroundColor(selectedIndex != nil && (isChosen || isOdd) ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)

                    if selectedIndex != nil {
                        Text(item.reason)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Button {
                            if currentIndex + 1 < rounds.count {
                                currentIndex += 1
                                selectedIndex = nil
                            } else {
                                let stars = max(1, (score * 3) / rounds.count)
                                progressStore.awardStars(stars, for: .funGames)
                                isFinished = true
                            }
                        } label: {
                            Text(currentIndex + 1 < rounds.count ? "Next Round" : "See Results")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.teal)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .padding(.horizontal)
                    }

                    Spacer()
                }
                .padding(.top, 16)
            }

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                CelebrationOverlay(
                    title: "Sharp Eyes!",
                    subtitle: "You spotted \(score) out of \(rounds.count) odd ones.",
                    starsEarned: max(1, (score * 3) / max(1, rounds.count)),
                    primaryButtonTitle: "Play Again",
                    onPrimary: { setupRounds() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Odd One Out")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if rounds.isEmpty { setupRounds() }
        }
    }

    private func cardColor(isChosen: Bool, isOdd: Bool) -> Color {
        guard selectedIndex != nil else { return Color(.secondarySystemGroupedBackground) }
        if isOdd { return .green }
        if isChosen { return .red }
        return Color(.secondarySystemGroupedBackground)
    }

    private func setupRounds() {
        let grade = progressStore.profile.selectedGrade
        switch grade {
        case .kg, .class1:
            rounds = [
                OddOneItem(prompt: "Spot the one that does NOT belong:", choices: ["🍎 Apple", "🍌 Banana", "🍇 Grapes", "🚗 Car"], oddIndex: 3, reason: "A car is a vehicle; the others are fruits!"),
                OddOneItem(prompt: "Which one cannot fly?", choices: ["🦅 Eagle", "🦋 Butterfly", "🐘 Elephant", "🐝 Bee"], oddIndex: 2, reason: "Elephants walk on land and cannot fly!"),
                OddOneItem(prompt: "Spot the odd number/shape:", choices: ["🔵 Circle", "🔴 Circle", "🟢 Circle", "🔺 Triangle"], oddIndex: 3, reason: "Three are circles, one is a triangle!")
            ]
        case .class2, .class3:
            rounds = [
                OddOneItem(prompt: "Which word is NOT an animal?", choices: ["Lion", "Dolphin", "Cactus", "Penguin"], oddIndex: 2, reason: "A cactus is a plant, not an animal!"),
                OddOneItem(prompt: "Which number is ODD?", choices: ["12", "18", "25", "30"], oddIndex: 2, reason: "25 is an odd number; 12, 18, and 30 are even."),
                OddOneItem(prompt: "Spot the odd one out:", choices: ["Mercury", "Mars", "Moon", "Venus"], oddIndex: 2, reason: "The Moon orbits Earth; the others are planets orbiting the Sun.")
            ]
        case .class4, .class5:
            rounds = [
                OddOneItem(prompt: "Which one is NOT a renewable energy source?", choices: ["Solar", "Wind", "Coal", "Hydro"], oddIndex: 2, reason: "Coal is a fossil fuel and non-renewable."),
                OddOneItem(prompt: "Which number is NOT a prime number?", choices: ["11", "13", "15", "17"], oddIndex: 2, reason: "15 = 3 × 5, so it is composite."),
                OddOneItem(prompt: "Which is NOT a sense organ?", choices: ["Eyes", "Ears", "Heart", "Nose"], oddIndex: 2, reason: "The heart pumps blood; eyes, ears, and nose are sense organs.")
            ]
        }
        currentIndex = 0
        selectedIndex = nil
        score = 0
        isFinished = false
    }
}
