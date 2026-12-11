import SwiftUI

private struct MazeLevel {
    let ruleTitle: String
    let gridValues: [Int] // 3x3 grid (index 0 = Start, index 8 = Goal)
    let isValid: (Int) -> Bool
}

struct MathsMazeGameView: View {
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss

    @State private var currentLevelIndex = 0
    @State private var levels: [MazeLevel] = []
    @State private var visitedIndices: [Int] = [0]
    @State private var mistakes = 0
    @State private var feedback: String?
    @State private var isFinished = false

    private var currentPosition: Int {
        visitedIndices.last ?? 0
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !levels.isEmpty && !isFinished {
                let level = levels[currentLevelIndex]

                VStack(spacing: 20) {
                    Text("Maze \(currentLevelIndex + 1) of \(levels.count)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    VStack(spacing: 6) {
                        Text("Rule: \(level.ruleTitle)")
                            .font(.title3.bold())
                            .multilineTextAlignment(.center)
                        Text("Tap neighboring tiles from Start (🦊) to Finish (🏁)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(.horizontal)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                        ForEach(0..<9, id: \.self) { idx in
                            let isVisited = visitedIndices.contains(idx)
                            let isCurrent = idx == currentPosition
                            let isGoal = idx == 8
                            let canTap = isAdjacent(from: currentPosition, to: idx) && !isVisited

                            Button {
                                handleTileTap(idx)
                            } label: {
                                VStack(spacing: 4) {
                                    if isCurrent {
                                        Text("🦊")
                                            .font(.title2)
                                    } else if isGoal {
                                        Text("🏁")
                                            .font(.title2)
                                    }
                                    Text("\(level.gridValues[idx])")
                                        .font(.title2.bold())
                                }
                                .frame(maxWidth: .infinity, minHeight: 86)
                                .background(tileColor(idx: idx, isVisited: isVisited, canTap: canTap))
                                .foregroundStyle(isVisited ? .white : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(canTap ? Color.blue : Color.clear, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                            .disabled(!canTap)
                        }
                    }
                    .padding(.horizontal)

                    if let feedback {
                        Text(feedback)
                            .font(.subheadline.bold())
                            .foregroundStyle(.red)
                    }

                    Button("Restart Maze") {
                        visitedIndices = [0]
                        feedback = nil
                    }
                    .buttonStyle(.glass)

                    Spacer()
                }
                .padding(.top, 12)
            }

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                let stars = mistakes == 0 ? 3 : (mistakes <= 2 ? 2 : 1)
                CelebrationOverlay(
                    title: "Maze Navigator!",
                    subtitle: "You cleared all \(levels.count) maths mazes with \(mistakes) wrong steps.",
                    starsEarned: stars,
                    primaryButtonTitle: "Play Again",
                    onPrimary: { setupLevels() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Mental Maths Maze")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if levels.isEmpty { setupLevels() }
        }
    }

    private func tileColor(idx: Int, isVisited: Bool, canTap: Bool) -> Color {
        if isVisited { return .blue }
        if idx == 8 { return Color.green.opacity(0.22) }
        return Color(.secondarySystemGroupedBackground)
    }

    private func isAdjacent(from a: Int, to b: Int) -> Bool {
        let r1 = a / 3, c1 = a % 3
        let r2 = b / 3, c2 = b % 3
        return abs(r1 - r2) + abs(c1 - c2) == 1
    }

    private func handleTileTap(_ idx: Int) {
        let level = levels[currentLevelIndex]
        if idx == 8 || level.isValid(level.gridValues[idx]) {
            visitedIndices.append(idx)
            feedback = nil
            HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)

            if idx == 8 {
                HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if currentLevelIndex + 1 < levels.count {
                        currentLevelIndex += 1
                        visitedIndices = [0]
                    } else {
                        let stars = mistakes == 0 ? 3 : (mistakes <= 2 ? 2 : 1)
                        let correct = max(1, levels.count)
                        progressStore.recordSession(category: .funGames, correct: correct, total: correct + mistakes, starsEarned: stars)
                        isFinished = true
                    }
                }
            }
        } else {
            mistakes += 1
            feedback = "Oops! \(level.gridValues[idx]) doesn't match the rule."
            HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
        }
    }

    private func setupLevels() {
        switch progressStore.profile.selectedGrade {
        case .kg, .class1:
            levels = [
                MazeLevel(
                    ruleTitle: "Step on numbers BIGGER than 5",
                    gridValues: [6, 8, 3, 2, 7, 9, 4, 1, 10],
                    isValid: { $0 > 5 }
                ),
                MazeLevel(
                    ruleTitle: "Step on EVEN numbers (2, 4, 6, 8...)",
                    gridValues: [2, 4, 5, 3, 6, 8, 7, 9, 10],
                    isValid: { $0 % 2 == 0 }
                )
            ]
        case .class2, .class3:
            levels = [
                MazeLevel(
                    ruleTitle: "Step on multiples of 5",
                    gridValues: [5, 10, 12, 7, 15, 20, 18, 22, 25],
                    isValid: { $0 % 5 == 0 }
                ),
                MazeLevel(
                    ruleTitle: "Step on multiples of 3",
                    gridValues: [3, 6, 8, 4, 9, 12, 10, 14, 15],
                    isValid: { $0 % 3 == 0 }
                )
            ]
        case .class4, .class5:
            levels = [
                MazeLevel(
                    ruleTitle: "Step on PRIME numbers",
                    gridValues: [2, 3, 4, 9, 5, 7, 15, 11, 13],
                    isValid: { n in
                        guard n > 1 else { return false }
                        for i in 2..<n where n % i == 0 { return false }
                        return true
                    }
                ),
                MazeLevel(
                    ruleTitle: "Step on multiples of 4",
                    gridValues: [4, 8, 10, 6, 12, 16, 14, 18, 20],
                    isValid: { $0 % 4 == 0 }
                )
            ]
        }
        currentLevelIndex = 0
        visitedIndices = [0]
        mistakes = 0
        feedback = nil
        isFinished = false
    }
}
