import SwiftUI

struct CelebrationOverlay: View {
    let title: String
    let subtitle: String
    let starsEarned: Int
    let primaryButtonTitle: String
    let onPrimary: () -> Void
    let onSecondary: () -> Void

    @State private var animateScale = false

    var body: some View {
        VStack(spacing: 20) {
            Text("🎉")
                .font(.system(size: 72))
                .scaleEffect(animateScale ? 1.08 : 0.8)
                .animation(.spring(response: 0.5, dampingFraction: 0.55).repeatCount(2, autoreverses: true), value: animateScale)

            Text(title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: "star.fill")
                        .font(.system(size: 34))
                        .foregroundColor(index < min(starsEarned, 3) ? .yellow : .gray.opacity(0.3))
                }
            }
            .padding(.vertical, 6)

            Text("+\(starsEarned) Stars Earned!")
                .font(.headline)
                .foregroundColor(.orange)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.14))
                .clipShape(Capsule())

            VStack(spacing: 12) {
                Button(action: onPrimary) {
                    Text(primaryButtonTitle)
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Button(action: onSecondary) {
                    Text("Back to Home")
                        .font(.subheadline.bold())
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                }
            }
            .padding(.top, 8)
        }
        .padding(28)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
        .padding(24)
        .onAppear {
            animateScale = true
        }
    }
}
