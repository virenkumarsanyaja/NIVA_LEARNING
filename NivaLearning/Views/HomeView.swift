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
                            Text("\(store.profile.selectedGrade.shortName) • Age \(store.profile.age)")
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

                    // Grade Switcher or Parental Lock Banner
                    VStack(alignment: .leading, spacing: 8) {
                        if store.profile.parentalLockEnabled {
                            HStack(spacing: 8) {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(.orange)
                                Text("Class set to \(store.profile.selectedGrade.shortName) for Age \(store.profile.age)")
                                    .font(.subheadline.bold())
                                Spacer()
                                Button("Parent") {
                                    showingProfileSheet = true
                                }
                                .font(.caption.bold())
                                .buttonStyle(.glass)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .glassEffect(.regular.tint(.orange), in: .capsule)
                            .padding(.horizontal, 20)
                        } else {
                            Text("Choose Class")
                                .font(.subheadline.bold())
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 20)

                            GradePickerBar(selectedGrade: $store.profile.selectedGrade) { _ in
                                HapticsManager.impact(.light, enabled: store.profile.hapticsEnabled)
                            }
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
                                        starsEarned: store.stars(for: category),
                                        complexityLevel: store.complexityTier(for: category)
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
                        Text("Questions automatically grow in complexity as you earn stars and grow older!")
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
    let complexityLevel: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(category.emoji)
                    .font(.system(size: 36))
                    .padding(10)
                    .background(Color.white.opacity(0.22))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                            .font(.caption.bold())
                        Text("\(starsEarned)")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.18))
                    .clipShape(Capsule())

                    Text("Lv \(complexityLevel)")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.9))
                }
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

    @State private var isParentUnlocked = false
    @State private var parentAnswer = ""
    @State private var showParentGateError = false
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
                }

                Section {
                    if isParentUnlocked {
                        Picker("Child's Age", selection: Binding(
                            get: { store.profile.age },
                            set: { store.updateAge($0) }
                        )) {
                            ForEach(StudentProfile.supportedAges, id: \.self) { age in
                                Text("\(age) years (\(GradeLevel.recommended(forAge: age).shortName))")
                                    .tag(age)
                            }
                        }

                        Toggle("Auto-Select Class by Age", isOn: $store.profile.autoClassFromAge)
                            .onChange(of: store.profile.autoClassFromAge) { _, auto in
                                if auto {
                                    store.profile.selectedGrade = GradeLevel.recommended(forAge: store.profile.age)
                                }
                            }

                        if !store.profile.autoClassFromAge {
                            Picker("Manual Class", selection: $store.profile.selectedGrade) {
                                ForEach(GradeLevel.allCases) { grade in
                                    Text(grade.badgeTitle).tag(grade)
                                }
                            }
                        }

                        Toggle("Lock Class Switching on Home", isOn: $store.profile.parentalLockEnabled)

                        NavigationLink {
                            ParentReportView()
                        } label: {
                            Label("View Parent Progress Report", systemImage: "chart.bar.doc.horizontal")
                                .font(.subheadline.bold())
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Parent Check: What is 7 × 6?")
                                .font(.subheadline.bold())
                            HStack {
                                TextField("Answer", text: $parentAnswer)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(.roundedBorder)
                                Button("Unlock") {
                                    if parentAnswer.trimmingCharacters(in: .whitespaces) == "42" {
                                        isParentUnlocked = true
                                        showParentGateError = false
                                    } else {
                                        showParentGateError = true
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            if showParentGateError {
                                Text("Incorrect answer. Try 7 × 6 again.")
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Parental Controls")
                } footer: {
                    Text("Setting your child's age automatically opens their matching class (KG for 4–5 yrs, Class 1 for 6 yrs, Class 2 for 7 yrs, etc.) and scales subject difficulty.")
                }

                Section("Preferences") {
                    Toggle("Voice Read-Aloud", isOn: $store.profile.soundEnabled)
                    Toggle("Haptic Feedback", isOn: $store.profile.hapticsEnabled)
                }

                Section("Progress & Subject Levels") {
                    HStack {
                        Text("Total Stars")
                        Spacer()
                        Text("\(store.totalStars) ⭐️")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(LearningCategory.allCases) { cat in
                        HStack {
                            Text("\(cat.emoji) \(cat.rawValue)")
                            Spacer()
                            Text("Lv \(store.complexityTier(for: cat)) • \(store.stars(for: cat)) ⭐️")
                                .foregroundStyle(.secondary)
                        }
                    }
                    if isParentUnlocked {
                        Button("Reset All Progress", role: .destructive) {
                            showResetAlert = true
                        }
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
