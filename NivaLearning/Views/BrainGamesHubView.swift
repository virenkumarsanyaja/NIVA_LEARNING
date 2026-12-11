import SwiftUI

struct BrainGamesHubView: View {
    @EnvironmentObject private var progressStore: ProgressStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Brain Boosters for \(progressStore.profile.selectedGrade.shortName)")
                        .font(.title2.bold())
                    Text("Fun games designed to sharpen memory, logic, focus, and word skills.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)

                VStack(spacing: 14) {
                    NavigationLink {
                        MemoryMatchGameView()
                    } label: {
                        gameRow(
                            emoji: "🃏",
                            title: "Memory Match",
                            subtitle: "Flip cards & train visual memory",
                            colors: [.purple, .pink]
                        )
                    }

                    NavigationLink {
                        PatternGameView()
                    } label: {
                        gameRow(
                            emoji: "🧩",
                            title: "Pattern Detective",
                            subtitle: "Spot the next shape or number in sequence",
                            colors: [.indigo, .blue]
                        )
                    }

                    NavigationLink {
                        WordScrambleGameView()
                    } label: {
                        gameRow(
                            emoji: "🔤",
                            title: "Word Scramble",
                            subtitle: "Unscramble letters to build words",
                            colors: [.orange, .red]
                        )
                    }

                    NavigationLink {
                        OddOneOutGameView()
                    } label: {
                        gameRow(
                            emoji: "🔍",
                            title: "Odd One Out",
                            subtitle: "Sharpen observation & spot what's different",
                            colors: [.teal, .green]
                        )
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Fun Brain Games")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func gameRow(emoji: String, title: String, subtitle: String, colors: [Color]) -> some View {
        HStack(spacing: 16) {
            Text(emoji)
                .font(.system(size: 38))
                .frame(width: 64, height: 64)
                .background(Color.white.opacity(0.22))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.9))
            }

            Spacer()

            Image(systemName: "chevron.right.circle.fill")
                .font(.title2)
                .foregroundColor(.white.opacity(0.85))
        }
        .padding(16)
        .background(
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: colors.first?.opacity(0.3) ?? .clear, radius: 8, x: 0, y: 4)
    }
}
