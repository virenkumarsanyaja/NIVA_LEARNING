import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var progressStore
    @State private var showingProfileSheet = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        @Bindable var store = progressStore

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    HStack(spacing: 14) {
                        Button {
                            showingProfileSheet = true
                        } label: {
                            Text(store.profile.avatarEmoji)
                                .font(.system(size: 38))
                                .frame(width: 60, height: 60)
                                .glassEffect(.regular.tint(.orange).interactive(), in: .circle)
                        }
                        .buttonStyle(.plain)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Hi, \(store.profile.name)!")
                                .font(.title2.bold())
                            Text(store.profile.selectedGrade.badgeTitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 6) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                            Text("\(store.totalStars)")
                                .font(.headline.bold())
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .glassEffect(.regular.interactive(), in: .capsule)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Grade Switcher
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Choose Class")
                            .font(.subheadline.bold())
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 20)

                        GradePickerBar(selectedGrade: $store.profile.selectedGrade) { _ in
                            HapticsManager.impact(.light, enabled: store.profile.hapticsEnabled)
                        }
                    }

                    // 4 Main Categories
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Explore & Play")
                            .font(.headline)
                            .padding(.horizontal, 20)

                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(LearningCategory.allCases) { category in
                                NavigationLink {
                                    destinationView(for: category)
                                } label: {
                                    CategoryCardLabel(
                                        category: category,
                                        starsEarned: store.stars(for: category)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    // Daily Brain Tip Banner
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("💡 Kid's Brain Tip")
                                .font(.headline)
                            Spacer()
                            Text("Sessions: \(store.sessionsCompleted)")
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                        }
                        Text("Try 1 Maths quiz and 1 Brain Game every day to level up your memory and focus!")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 28)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Niva Learning")
                        .font(.headline.bold())
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingProfileSheet = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showingProfileSheet) {
                ProfileSettingsSheet()
            }
        }
    }

    @ViewBuilder
    private func destinationView(for category: LearningCategory) -> some View {
        switch category {
        case .maths, .english, .evs:
            QuizView(category: category)
        case .funGames:
            BrainGamesHubView()
        }
    }
}

private struct CategoryCardLabel: View {
    let category: LearningCategory
    let starsEarned: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(category.emoji)
                    .font(.system(size: 36))
                    .padding(10)
                    .background(Color.white.opacity(0.22))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption.bold())
                    Text("\(starsEarned)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.black.opacity(0.18))
                .clipShape(Capsule())
            }

            Spacer(minLength: 6)

            Text(category.rawValue)
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text(category.subtitle)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.9))
                .lineLimit(2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 164, alignment: .leading)
        .background(
            LinearGradient(
                colors: category.gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: category.gradientColors.first?.opacity(0.32) ?? .clear, radius: 10, x: 0, y: 6)
    }
}

private struct ProfileSettingsSheet: View {
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss
    @State private var showResetAlert = false

    var body: some View {
        @Bindable var store = progressStore

        NavigationStack {
            Form {
                Section("Student Profile") {
                    TextField("Student Name", text: $store.profile.name)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(StudentProfile.availableAvatars, id: \.self) { avatar in
                                Button {
                                    store.profile.avatarEmoji = avatar
                                } label: {
                                    Text(avatar)
                                        .font(.system(size: 30))
                                        .padding(8)
                                        .background(
                                            store.profile.avatarEmoji == avatar
                                            ? Color.orange.opacity(0.25)
                                            : Color.clear
                                        )
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Picker("Class", selection: $store.profile.selectedGrade) {
                        ForEach(GradeLevel.allCases) { grade in
                            Text(grade.badgeTitle).tag(grade)
                        }
                    }
                }

                Section("Preferences") {
                    Toggle("Voice Read-Aloud", isOn: $store.profile.soundEnabled)
                    Toggle("Haptic Feedback", isOn: $store.profile.hapticsEnabled)
                }

                Section("Progress") {
                    HStack {
                        Text("Total Stars")
                        Spacer()
                        Text("\(store.totalStars) ⭐️")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Sessions Completed")
                        Spacer()
                        Text("\(store.sessionsCompleted)")
                            .foregroundStyle(.secondary)
                    }
                    Button("Reset All Progress", role: .destructive) {
                        showResetAlert = true
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Reset Progress?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetProgress()
                }
            } message: {
                Text("This will clear all earned stars and completed session counts.")
            }
        }
    }
}
