import SwiftUI

struct OnboardingView: View {
    @Environment(ProgressStore.self) private var progressStore
    @State private var name: String = ""
    @State private var selectedAvatar: String = "🦁"
    @State private var selectedAge: Int = 5
    @State private var selectedGrade: GradeLevel = .kg

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("🌟")
                            .font(.system(size: 64))
                        Text("Welcome to Niva Learning!")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("Learn Maths, English, EVS & play brain-sharpening games from KG to Class 5.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 16)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("What's your name?")
                            .font(.headline)
                        TextField("Enter your name", text: $name)
                            .padding(14)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Pick your buddy avatar")
                            .font(.headline)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                            ForEach(StudentProfile.availableAvatars, id: \.self) { avatar in
                                Button {
                                    selectedAvatar = avatar
                                    HapticsManager.impact(.light)
                                } label: {
                                    Text(avatar)
                                        .font(.system(size: 36))
                                        .frame(maxWidth: .infinity, minHeight: 62)
                                        .background(
                                            selectedAvatar == avatar
                                            ? Color.orange.opacity(0.24)
                                            : Color(.secondarySystemBackground)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(selectedAvatar == avatar ? Color.orange : Color.clear, lineWidth: 2.5)
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Child's Age")
                                .font(.headline)
                            Spacer()
                            Text("Auto-sets \(GradeLevel.recommended(forAge: selectedAge).shortName)")
                                .font(.caption.bold())
                                .foregroundStyle(.orange)
                        }

                        Picker("Child's Age", selection: $selectedAge) {
                            ForEach(StudentProfile.supportedAges, id: \.self) { age in
                                Text("\(age) yrs").tag(age)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: selectedAge) { _, newAge in
                            selectedGrade = GradeLevel.recommended(forAge: newAge)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Starting Class")
                            .font(.headline)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(GradeLevel.allCases) { grade in
                                Button {
                                    selectedGrade = grade
                                    HapticsManager.impact(.light)
                                } label: {
                                    HStack {
                                        Text(grade.emoji)
                                        Text(grade.shortName)
                                            .font(.subheadline.bold())
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        selectedGrade == grade
                                        ? Color.blue
                                        : Color(.secondarySystemBackground)
                                    )
                                    .foregroundStyle(selectedGrade == grade ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Button {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        progressStore.profile.name = trimmed.isEmpty ? "Little Explorer" : trimmed
                        progressStore.profile.avatarEmoji = selectedAvatar
                        progressStore.profile.age = selectedAge
                        progressStore.profile.selectedGrade = selectedGrade
                        progressStore.hasCompletedOnboarding = true
                    } label: {
                        Text("Start Learning!")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.pink)
                    .padding(.top, 8)
                }
                .padding(22)
            }
        }
    }
}
