import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    @State private var opacity = 0.0

    var body: some View {
        ZStack {
            CustomBackground()

            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.bfPrimaryGreen.opacity(0.3), Color.bfDarkGreen.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .blur(radius: 40)
                        .scaleEffect(isAnimating ? 1.2 : 0.8)
                        .opacity(isAnimating ? 0.6 : 0.3)

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.bfPrimaryGreen, Color.bfDarkGreen],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 140, height: 140)
                        .shadow(color: Color.bfPrimaryGreen.opacity(0.5), radius: 30)

                    CustomIcon(name: "sportscourt.fill", size: 70, color: .bfTextPrimary)
                }
                .scaleEffect(isAnimating ? 1.0 : 0.5)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
            }
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                isAnimating = true
            }
            withAnimation(.easeIn(duration: 0.5)) {
                opacity = 1.0
            }
        }
    }
}
