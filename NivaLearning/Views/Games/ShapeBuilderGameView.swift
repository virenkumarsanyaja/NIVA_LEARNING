import SwiftUI

private struct TangramPuzzle {
    let title: String
    let targetEmoji: String
    let hint: String
    let requiredPieces: [String]
    let availablePieces: [String]
}

struct ShapeBuilderGameView: View {
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss

    @State private var puzzles: [TangramPuzzle] = []
    @State private var currentIndex = 0
    @State private var placedPieces: [String] = []
    @State private var feedback: String?
    @State private var score = 0
    @State private var isFinished = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if !puzzles.isEmpty && !isFinished {
                let puzzle = puzzles[currentIndex]

                VStack(spacing: 20) {
                    ProgressView(value: Double(currentIndex + 1), total: Double(puzzles.count))
                        .tint(.indigo)
                        .padding(.horizontal)

                    Text("Shape \(currentIndex + 1) of \(puzzles.count)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    VStack(spacing: 10) {
                        Text(puzzle.targetEmoji)
                            .font(.system(size: 64))
                        Text("Build: \(puzzle.title)")
                            .font(.title3.bold())
                        Text(puzzle.hint)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal)

                    // Placed slots
                    HStack(spacing: 12) {
                        ForEach(0..<puzzle.requiredPieces.count, id: \.self) { idx in
                            let piece = idx < placedPieces.count ? placedPieces[idx] : "⬜️"
                            Text(piece)
                                .font(.system(size: 38))
                                .frame(width: 68, height: 68)
                                .background(Color(.secondarySystemGroupedBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(idx < placedPieces.count ? Color.indigo : Color.gray.opacity(0.3), lineWidth: 2)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }

                    Text("Tap the matching shapes in order:")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(puzzle.availablePieces.indices, id: \.self) { idx in
                            let piece = puzzle.availablePieces[idx]
                            Button {
                                placePiece(piece)
                            } label: {
                                Text(piece)
                                    .font(.system(size: 36))
                                    .frame(maxWidth: .infinity, minHeight: 72)
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)

                    if let feedback {
                        Text(feedback)
                            .font(.headline)
                            .foregroundStyle(feedback.contains("Perfect") ? .green : .red)
                    }

                    Button("Clear Pieces") {
                        placedPieces = []
                        feedback = nil
                    }
                    .buttonStyle(.glass)

                    Spacer()
                }
                .padding(.top, 12)
            }

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                let stars = max(1, (score * 3) / max(1, puzzles.count))
                CelebrationOverlay(
                    title: "Shape Master!",
                    subtitle: "You built \(score) out of \(puzzles.count) shape puzzles.",
                    starsEarned: stars,
                    primaryButtonTitle: "Build Again",
                    onPrimary: { setupPuzzles() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Shape & Tangram Builder")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if puzzles.isEmpty { setupPuzzles() }
        }
    }

    private func placePiece(_ piece: String) {
        let target = puzzles[currentIndex].requiredPieces
        guard placedPieces.count < target.count else { return }

        HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
        placedPieces.append(piece)

        if placedPieces.count == target.count {
            if placedPieces == target {
                score += 1
                feedback = "Perfect match!"
                HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                    advance()
                }
            } else {
                feedback = "Not quite! Try those shapes again."
                HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    placedPieces = []
                    feedback = nil
                }
            }
        }
    }

    private func advance() {
        if currentIndex + 1 < puzzles.count {
            currentIndex += 1
            placedPieces = []
            feedback = nil
        } else {
            let stars = max(1, (score * 3) / max(1, puzzles.count))
            progressStore.recordSession(category: .funGames, correct: score, total: puzzles.count, starsEarned: stars)
            isFinished = true
        }
    }

    private func setupPuzzles() {
        puzzles = [
            TangramPuzzle(
                title: "Cozy House",
                targetEmoji: "🏠",
                hint: "Roof on top (Triangle), Wall below (Square), Door (Rectangle)",
                requiredPieces: ["🔺", "🟦", "🚪"],
                availablePieces: ["🔺", "🟦", "🚪", "🔵", "⭐️", "🌙"]
            ),
            TangramPuzzle(
                title: "Space Rocket",
                targetEmoji: "🚀",
                hint: "Nose cone (Triangle), Body (Rectangle), Booster (Fire)",
                requiredPieces: ["🔺", "⬜️", "🔥"],
                availablePieces: ["🔥", "🔺", "🔵", "⬜️", "🌿", "💎"]
            ),
            TangramPuzzle(
                title: "Traffic Light",
                targetEmoji: "🚦",
                hint: "Top to bottom: Red circle, Yellow circle, Green circle",
                requiredPieces: ["🔴", "🟡", "🟢"],
                availablePieces: ["🟢", "🔵", "🔴", "🔺", "🟡", "🟣"]
            ),
            TangramPuzzle(
                title: "Snowman",
                targetEmoji: "⛄️",
                hint: "Small head, medium middle, big base (all white circles)",
                requiredPieces: ["⚪️", "⚪️", "⚪️"],
                availablePieces: ["🔺", "⚪️", "🟦", "⭐️", "🟡", "🟩"]
            )
        ]
        currentIndex = 0
        placedPieces = []
        feedback = nil
        score = 0
        isFinished = false
    }
}
