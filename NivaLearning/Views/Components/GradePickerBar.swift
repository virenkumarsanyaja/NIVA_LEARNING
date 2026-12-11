import SwiftUI

struct GradePickerBar: View {
    @Binding var selectedGrade: GradeLevel
    let onSelect: (GradeLevel) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(GradeLevel.allCases) { grade in
                    let isSelected = grade == selectedGrade
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedGrade = grade
                        }
                        onSelect(grade)
                    } label: {
                        HStack(spacing: 6) {
                            Text(grade.emoji)
                                .font(.subheadline)
                            Text(grade.shortName)
                                .font(.subheadline.bold())
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .foregroundColor(isSelected ? .white : .primary)
                        .background(
                            Group {
                                if isSelected {
                                    LinearGradient(
                                        colors: [Color.orange, Color.pink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                } else {
                                    Color(.secondarySystemBackground)
                                }
                            }
                        )
                        .clipShape(Capsule())
                        .shadow(color: isSelected ? Color.pink.opacity(0.3) : .clear, radius: 6, x: 0, y: 3)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
    }
}
