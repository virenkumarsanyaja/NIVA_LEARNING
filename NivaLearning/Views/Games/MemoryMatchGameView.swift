import SwiftUI

private struct MemoryCard: Identifiable {
    let id = UUID()
    let emoji: String
    var isFaceUp = false
    var isMatched = false
}

struct MemoryMatchGameView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var cards: [MemoryCard] = []
    @State private var firstSelectedIndex: Int?
    @State private var isEvaluating = false
    @State private var moves = 0
    @State private var matchedPairs = 0
    @State private var isFinished = false
    @State private var earnedStars = 0

    private var pairCount: Int {
        switch progressStore.profile.selectedGrade {
        case .kg, .class1: return 4
        case .class2, .class3: return 6
        case .class4, .class5: return 8
        }
    }

    private var gridColumns: [GridItem] {
        let count = pairCount == 8 ? 4 : (pairCount == 6 ? 3 : 4)
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 18) {
                HStack {
                    Label("Pairs: \(matchedPairs)/\(pairCount)", systemImage: "square.grid.2x2.fill")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(Capsule())

                    Spacer()

                    Label("Moves: \(moves)", systemImage: "hand.tap.fill")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(Capsule())
                }
                .padding(.horizontal)

                Text("Flip two cards to find matching pairs!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(cards.indices, id: \.self) { index in
                        let card = cards[index]
                        Button {
                            handleTap(at: index)
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(
                                        card.isMatched
                                        ? Color.green.opacity(0.22)
                                        : (card.isFaceUp ? Color.white : Color.purple)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(card.isMatched ? Color.green : Color.purple.opacity(0.3), lineWidth: 2)
                                    )

                                if card.isFaceUp || card.isMatched {
                                    Text(card.emoji)
                                        .font(.system(size: 38))
                                } else {
                                    Image(systemName: "questionmark")
                                        .font(.title2.bold())
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(height: pairCount == 8 ? 82 : 98)
                            .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 3)
                        }
                        .buttonStyle(.plain)
                        .disabled(card.isFaceUp || card.isMatched || isEvaluating)
                    }
                }
                .padding(.horizontal)

                Spacer()

                Button {
                    startNewGame()
                } label: {
                    Label("Restart Game", systemImage: "arrow.clockwise")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.purple.opacity(0.14))
                        .foregroundColor(.purple)
                        .clipShape(Capsule())
                }
                .padding(.bottom)
            }
            .padding(.top, 12)

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                CelebrationOverlay(
                    title: "Sharp Memory!",
                    subtitle: "You matched all \(pairCount) pairs in \(moves) moves.",
                    starsEarned: earnedStars,
                    primaryButtonTitle: "Play Again",
                    onPrimary: { startNewGame() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Memory Match")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if cards.isEmpty { startNewGame() }
        }
    }

    private func startNewGame() {
        let pool = ["🐶", "🐱", "🐼", "🦊", "🦁", "🐸", "🦋", "🚀", "🌈", "🍓", "⚽", "🎸"]
        let chosen = Array(pool.shuffled().prefix(pairCount))
        cards = (chosen + chosen).shuffled().map { MemoryCard(emoji: $0) }
        firstSelectedIndex = nil
        isEvaluating = false
        moves = 0
        matchedPairs = 0
        isFinished = false
        earnedStars = 0
    }

    private func handleTap(at index: Int) {
        HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
        cards[index].isFaceUp = true

        if let firstIndex = firstSelectedIndex {
            moves += 1
            if cards[firstIndex].emoji == cards[index].emoji {
                cards[firstIndex].isMatched = true
                cards[index].isMatched = true
                matchedPairs += 1
                firstSelectedIndex = nil
                HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)

                if matchedPairs == pairCount {
                    earnedStars = moves <= pairCount + 3 ? 3 : (moves <= pairCount * 2 ? 2 : 1)
                    progressStore.awardStars(earnedStars, for: .funGames)
                    isFinished = true
                }
            } else {
                isEvaluating = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                    cards[firstIndex].isFaceUp = false
                    cards[index].isFaceUp = false
                    firstSelectedIndex = nil
                    isEvaluating = false
                }
            }
        } else {
            firstSelectedIndex = index
        }
    }
}
