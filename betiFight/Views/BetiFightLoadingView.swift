import SwiftUI

struct BetiFightLoadingView: View {
    @State private var bfGradientPhase: CGFloat = 0
    @State private var bfTitleOpacity: Double = 0
    @State private var bfIconScale: CGFloat = 0.8
    @State private var bfIconRotation: Double = 0

    var body: some View {
        ZStack {
            bfAnimatedGradient
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.bfPrimaryGreen.opacity(0.2))
                        .frame(width: 120, height: 120)
                        .blur(radius: 20)
                        .scaleEffect(bfIconScale)

                    Image(systemName: "sportscourt.fill")
                        .font(.system(size: 56, weight: .medium))
                        .foregroundStyle(.white)
                        .scaleEffect(bfIconScale)
                        .rotationEffect(.degrees(bfIconRotation))
                }
                .opacity(bfTitleOpacity)

                Text("betiFight")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .opacity(bfTitleOpacity)

                VStack(spacing: 12) {
                    Text("Preparing...")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.8))

                    TimelineView(.periodic(from: Date.now, by: 0.4)) { timeline in
                        let idx = Int(timeline.date.timeIntervalSinceReferenceDate / 0.4) % 3
                        HStack(spacing: 6) {
                            ForEach(0..<3, id: \.self) { index in
                                Circle()
                                    .fill(Color.bfPrimaryGreen)
                                    .frame(width: 8, height: 8)
                                    .scaleEffect(idx == index ? 1.2 : 0.9)
                                    .opacity(idx == index ? 1 : 0.5)
                            }
                        }
                    }
                }
                .opacity(bfTitleOpacity)

                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                bfTitleOpacity = 1
                bfIconScale = 1.0
            }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                bfIconRotation = 8
            }
        }
    }

    private var bfAnimatedGradient: some View {
        LinearGradient(
            colors: [
                Color.bfBackground,
                Color.bfPrimaryGreen.opacity(0.15),
                Color.bfDarkGreen.opacity(0.2),
                Color.bfBackground
            ],
            startPoint: UnitPoint(x: bfGradientPhase, y: 0),
            endPoint: UnitPoint(x: bfGradientPhase + 1, y: 1)
        )
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                bfGradientPhase = 1
            }
        }
    }

}
