import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @State private var showingProfileSheet = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    HStack(spacing: 14) {
                        Button {
                            showingProfileSheet = true
                        } label: {
                            Text(progressStore.profile.avatarEmoji)
                                .font(.system(size: 38))
                                .frame(width: 60, height: 60)
                                .background(Color.orange.opacity(0.16))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Hi, \(progressStore.profile.name)!")
                                .font(.title2.bold())
                            Text(progressStore.profile.selectedGrade.badgeTitle)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 6) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("\(progressStore.totalStars)")
                                .font(.headline.bold())
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Grade Switcher
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Choose Class")
                            .font(.subheadline.bold())
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 20)

                        GradePickerBar(selectedGrade: $progressStore.profile.selectedGrade) { _ in
                            HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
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
                                        starsEarned: progressStore.stars(for: category)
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
                            Text("Sessions: \(progressStore.sessionsCompleted)")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                        }
                        Text("Try 1 Maths quiz and 1 Brain Game every day to level up your memory and focus!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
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
                            .foregroundColor(.secondary)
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
                        .foregroundColor(.yellow)
                        .font(.caption.bold())
                    Text("\(starsEarned)")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.black.opacity(0.18))
                .clipShape(Capsule())
            }

            Spacer(minLength: 6)

            Text(category.rawValue)
                .font(.title3.bold())
                .foregroundColor(.white)

            Text(category.subtitle)
                .font(.caption)
                .foregroundColor(.white.opacity(0.9))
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
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Student Profile") {
                    TextField("Student Name", text: $progressStore.profile.name)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(StudentProfile.availableAvatars, id: \.self) { avatar in
                                Button {
                                    progressStore.profile.avatarEmoji = avatar
                                } label: {
                                    Text(avatar)
                                        .font(.system(size: 30))
                                        .padding(8)
                                        .background(
                                            progressStore.profile.avatarEmoji == avatar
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

                    Picker("Class", selection: $progressStore.profile.selectedGrade) {
                        ForEach(GradeLevel.allCases) { grade in
                            Text(grade.badgeTitle).tag(grade)
                        }
                    }
                }

                Section("Preferences") {
                    Toggle("Voice Read-Aloud", isOn: $progressStore.profile.soundEnabled)
                    Toggle("Haptic Feedback", isOn: $progressStore.profile.hapticsEnabled)
                }

                Section("Progress") {
                    HStack {
                        Text("Total Stars")
                        Spacer()
                        Text("\(progressStore.totalStars) ⭐️")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Sessions Completed")
                        Spacer()
                        Text("\(progressStore.sessionsCompleted)")
                            .foregroundColor(.secondary)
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
                    progressStore.resetProgress()
                }
            } message: {
                Text("This will clear all earned stars and completed session counts.")
            }
        }
    }
}
