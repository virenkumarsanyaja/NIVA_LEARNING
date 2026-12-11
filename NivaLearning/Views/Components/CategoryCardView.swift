import SwiftUI

struct CategoryCardView: View {
    let category: LearningCategory
    let starsEarned: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(category.emoji)
                        .font(.system(size: 38))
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
            .shadow(color: category.gradientColors.first?.opacity(0.35) ?? .clear, radius: 10, x: 0, y: 6)
        }
        .buttonStyle(.plain)
    }
}
