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
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: "star.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(index < min(starsEarned, 3) ? Color.yellow : Color.gray.opacity(0.3))
                }
            }
            .padding(.vertical, 6)

            Text("+\(starsEarned) Stars Earned!")
                .font(.headline)
                .foregroundStyle(.orange)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .glassEffect(.regular.tint(.orange), in: .capsule)

            VStack(spacing: 12) {
                Button(action: onPrimary) {
                    Text(primaryButtonTitle)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
                .tint(.purple)

                Button(action: onSecondary) {
                    Text("Back to Home")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                }
            }
            .padding(.top, 8)
        }
        .padding(28)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
        .padding(24)
        .onAppear {
            animateScale = true
        }
    }
}
