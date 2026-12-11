import SwiftUI

private struct PatternPuzzle {
    let sequence: [String]
    let options: [String]
    let correctIndex: Int
    let hint: String
}

struct PatternGameView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var puzzles: [PatternPuzzle] = []
    @State private var currentIndex = 0
    @State private var selectedOption: Int?
    @State private var score = 0
    @State private var isFinished = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !puzzles.isEmpty && !isFinished {
                let puzzle = puzzles[currentIndex]
                VStack(spacing: 22) {
                    ProgressView(value: Double(currentIndex + 1), total: Double(puzzles.count))
                        .tint(.purple)
                        .padding(.horizontal)

                    Text("Puzzle \(currentIndex + 1) of \(puzzles.count)")
                        .font(.subheadline.bold())
                        .foregroundColor(.secondary)

                    Text("What comes next in the pattern?")
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)

                    HStack(spacing: 10) {
                        ForEach(puzzle.sequence.indices, id: \.self) { idx in
                            Text(puzzle.sequence[idx])
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .frame(minWidth: 48, minHeight: 56)
                                .padding(.horizontal, 6)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        Text("❓")
                            .font(.system(size: 28))
                            .frame(minWidth: 48, minHeight: 56)
                            .background(Color.purple.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(puzzle.options.indices, id: \.self) { idx in
                            let isChosen = selectedOption == idx
                            let isCorrect = idx == puzzle.correctIndex
                            Button {
                                guard selectedOption == nil else { return }
                                selectedOption = idx
                                if isCorrect {
                                    score += 1
                                    HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
                                } else {
                                    HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
                                }
                            } label: {
                                Text(puzzle.options[idx])
                                    .font(.title2.bold())
                                    .frame(maxWidth: .infinity, minHeight: 74)
                                    .background(backgroundColor(isChosen: isChosen, isCorrect: isCorrect))
                                    .foregroundColor(selectedOption != nil && (isChosen || isCorrect) ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)

                    if selectedOption != nil {
                        Text(puzzle.hint)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Button {
                            if currentIndex + 1 < puzzles.count {
                                currentIndex += 1
                                selectedOption = nil
                            } else {
                                let stars = max(1, (score * 3) / puzzles.count)
                                progressStore.awardStars(stars, for: .funGames)
                                isFinished = true
                            }
                        } label: {
                            Text(currentIndex + 1 < puzzles.count ? "Next Pattern" : "Finish")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.purple)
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
                    title: "Pattern Pro!",
                    subtitle: "You solved \(score) out of \(puzzles.count) patterns.",
                    starsEarned: max(1, (score * 3) / max(1, puzzles.count)),
                    primaryButtonTitle: "Play Again",
                    onPrimary: { loadPuzzles() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Pattern Detective")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if puzzles.isEmpty { loadPuzzles() }
        }
    }

    private func backgroundColor(isChosen: Bool, isCorrect: Bool) -> Color {
        guard selectedOption != nil else { return Color(.secondarySystemGroupedBackground) }
        if isCorrect { return .green }
        if isChosen { return .red }
        return Color(.secondarySystemGroupedBackground)
    }

    private func loadPuzzles() {
        let grade = progressStore.profile.selectedGrade
        switch grade {
        case .kg, .class1:
            puzzles = [
                PatternPuzzle(sequence: ["🔴", "🔵", "🔴", "🔵"], options: ["🔴", "🟢", "🟡", "🟣"], correctIndex: 0, hint: "Red and Blue take turns!"),
                PatternPuzzle(sequence: ["⭐️", "🌙", "⭐️", "🌙"], options: ["☀️", "⭐️", "☁️", "🌈"], correctIndex: 1, hint: "Star, Moon, Star, Moon... next is Star!"),
                PatternPuzzle(sequence: ["1", "2", "3", "4"], options: ["6", "5", "2", "8"], correctIndex: 1, hint: "Count up by 1: 1, 2, 3, 4, 5!"),
                PatternPuzzle(sequence: ["🍎", "🍎", "🍌", "🍎", "🍎"], options: ["🍎", "🍌", "🍇", "🍊"], correctIndex: 1, hint: "Two apples, then one banana!")
            ]
        case .class2, .class3:
            puzzles = [
                PatternPuzzle(sequence: ["2", "4", "6", "8"], options: ["9", "10", "12", "11"], correctIndex: 1, hint: "Add 2 each time: 8 + 2 = 10."),
                PatternPuzzle(sequence: ["5", "10", "15", "20"], options: ["22", "24", "25", "30"], correctIndex: 2, hint: "Skip counting by 5s!"),
                PatternPuzzle(sequence: ["🔺", "🟦", "🟣", "🔺", "🟦"], options: ["🔺", "🟣", "🟦", "⭐️"], correctIndex: 1, hint: "Triangle, Square, Circle repeats!"),
                PatternPuzzle(sequence: ["30", "25", "20", "15"], options: ["10", "12", "5", "8"], correctIndex: 0, hint: "Subtract 5 each step: 15 - 5 = 10.")
            ]
        case .class4, .class5:
            puzzles = [
                PatternPuzzle(sequence: ["2", "4", "8", "16"], options: ["24", "30", "32", "20"], correctIndex: 2, hint: "Double each number: 16 × 2 = 32."),
                PatternPuzzle(sequence: ["1", "4", "9", "16"], options: ["20", "24", "25", "36"], correctIndex: 2, hint: "Square numbers: 1², 2², 3², 4², 5² = 25."),
                PatternPuzzle(sequence: ["1", "1", "2", "3", "5"], options: ["7", "8", "9", "10"], correctIndex: 1, hint: "Fibonacci pattern: add the last two (3 + 5 = 8)."),
                PatternPuzzle(sequence: ["100", "90", "81", "73"], options: ["66", "65", "64", "60"], correctIndex: 0, hint: "Subtract 10, then 9, then 8, then 7: 73 - 7 = 66.")
            ]
        }
        currentIndex = 0
        selectedOption = nil
        score = 0
        isFinished = false
    }
}
