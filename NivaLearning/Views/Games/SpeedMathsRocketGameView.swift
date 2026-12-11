import SwiftUI

struct SpeedMathsRocketGameView: View {
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss

    @State private var timeRemaining = 45
    @State private var isRunning = false
    @State private var isFinished = false
    @State private var score = 0
    @State private var attempted = 0
    @State private var prompt = ""
    @State private var options: [Int] = []
    @State private var correctAnswer = 0
    @State private var rocketProgress: Double = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 20) {
                HStack {
                    Label("\(timeRemaining)s", systemImage: "timer")
                        .font(.headline.monospacedDigit())
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .glassEffect(.regular.tint(timeRemaining <= 10 ? .red : .blue), in: .capsule)

                    Spacer()

                    Label("Score: \(score)", systemImage: "flame.fill")
                        .font(.headline)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .glassEffect(.regular.tint(.orange), in: .capsule)
                }
                .padding(.horizontal)

                // Rocket altitude bar
                VStack(spacing: 8) {
                    HStack {
                        Text("🌍")
                            .font(.title2)
                        ProgressView(value: min(1.0, rocketProgress))
                            .tint(.orange)
                        Text("🚀")
                            .font(.title2)
                            .offset(x: 0, y: isRunning ? -2 : 0)
                            .animation(.easeInOut(duration: 0.25), value: rocketProgress)
                        Text("🌕")
                            .font(.title2)
                    }
                    Text("Solve fast to boost your rocket to the Moon!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal)

                if !isRunning && !isFinished {
                    Spacer()
                    VStack(spacing: 16) {
                        Text("🚀")
                            .font(.system(size: 72))
                        Text("Speed Maths Rocket")
                            .font(.title2.bold())
                        Text("45 seconds • \(progressStore.profile.selectedGrade.shortName) • Lv \(progressStore.complexityTier(for: .maths))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button {
                            startGame()
                        } label: {
                            Text("Launch Rocket!")
                                .font(.headline)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.orange)
                    }
                    Spacer()
                } else if isRunning {
                    VStack(spacing: 18) {
                        Text(prompt)
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity, minHeight: 110)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .padding(.horizontal)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(options, id: \.self) { value in
                                Button {
                                    handleAnswer(value)
                                } label: {
                                    Text("\(value)")
                                        .font(.title.bold())
                                        .frame(maxWidth: .infinity, minHeight: 80)
                                        .background(Color(.secondarySystemGroupedBackground))
                                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                    Spacer()
                }
            }
            .padding(.top, 12)

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                let stars = score >= 10 ? 3 : (score >= 5 ? 2 : 1)
                CelebrationOverlay(
                    title: "Rocket Landed!",
                    subtitle: "You solved \(score) sums in 45 seconds.",
                    starsEarned: stars,
                    primaryButtonTitle: "Fly Again",
                    onPrimary: { startGame() },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("Speed Maths Rocket")
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(timer) { _ in
            guard isRunning else { return }
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                finishGame()
            }
        }
    }

    private func startGame() {
        timeRemaining = 45
        score = 0
        attempted = 0
        rocketProgress = 0
        isFinished = false
        isRunning = true
        nextProblem()
    }

    private func finishGame() {
        isRunning = false
        isFinished = true
        let stars = score >= 10 ? 3 : (score >= 5 ? 2 : 1)
        progressStore.recordSession(category: .funGames, correct: score, total: max(1, attempted), starsEarned: stars)
    }

    private func handleAnswer(_ chosen: Int) {
        attempted += 1
        if chosen == correctAnswer {
            score += 1
            rocketProgress = min(1.0, Double(score) / 12.0)
            HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
        } else {
            HapticsManager.notify(.error, enabled: progressStore.profile.hapticsEnabled)
        }
        nextProblem()
    }

    private func nextProblem() {
        let grade = progressStore.profile.selectedGrade
        let tier = progressStore.complexityTier(for: .maths)
        let a: Int
        let b: Int
        let ans: Int

        switch grade {
        case .kg:
            a = Int.random(in: 1...(3 + tier))
            b = Int.random(in: 1...(3 + tier))
            ans = a + b
            prompt = "\(a) + \(b) = ?"
        case .class1:
            a = Int.random(in: 2...(6 + tier * 2))
            b = Int.random(in: 1...(5 + tier * 2))
            if Bool.random() {
                ans = a + b
                prompt = "\(a) + \(b) = ?"
            } else {
                let big = max(a, b) + 2
                let small = min(a, b)
                ans = big - small
                prompt = "\(big) - \(small) = ?"
            }
        case .class2:
            a = Int.random(in: 10...(20 + tier * 10))
            b = Int.random(in: 5...(15 + tier * 5))
            ans = a + b
            prompt = "\(a) + \(b) = ?"
        case .class3:
            a = Int.random(in: 2...(6 + tier * 2))
            b = Int.random(in: 2...9)
            ans = a * b
            prompt = "\(a) × \(b) = ?"
        case .class4:
            a = Int.random(in: 6...(10 + tier * 3))
            b = Int.random(in: 3...12)
            ans = a * b
            prompt = "\(a) × \(b) = ?"
        case .class5:
            let base = [20, 40, 60, 80, 100].randomElement() ?? 60
            let pct = [10, 25, 50].randomElement() ?? 25
            ans = (base * pct) / 100
            prompt = "\(pct)% of \(base) = ?"
        }

        correctAnswer = ans
        var set: Set<Int> = [ans]
        while set.count < 4 {
            let candidate = max(0, ans + Int.random(in: -5...5))
            set.insert(candidate)
        }
        options = Array(set).shuffled()
    }
}
