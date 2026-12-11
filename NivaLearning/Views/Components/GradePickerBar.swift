import SwiftUI

struct GradePickerBar: View {
    @Binding var selectedGrade: GradeLevel
    let onSelect: (GradeLevel) -> Void
    @Namespace private var glassNamespace

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 10) {
                    ForEach(GradeLevel.allCases) { grade in
                        let isSelected = grade == selectedGrade
                        Button {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.72)) {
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
                            .foregroundStyle(isSelected ? .white : .primary)
                            .glassEffect(
                                isSelected
                                    ? .regular.tint(.pink).interactive()
                                    : .regular.interactive(),
                                in: .capsule
                            )
                            .glassEffectID(grade.id, in: glassNamespace)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
        }
    }
}
