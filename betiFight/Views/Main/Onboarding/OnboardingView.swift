import SwiftUI

struct OnboardingView: View {
    @Binding var isComplete: Bool
    @State private var currentPage = 0

    let pages: [OnboardingPage] = [
        OnboardingPage(icon: "sportscourt.fill", title: "Welcome", description: "Your ultimate companion for matches, news and statistics."),
        OnboardingPage(icon: "sportscourt.fill", title: "Follow Matches", description: "Live scores, schedules and detailed match information."),
        OnboardingPage(icon: "newspaper.fill", title: "Read News", description: "Latest news and updates from trusted sources."),
        OnboardingPage(icon: "chart.bar.fill", title: "Track Stats", description: "Monitor your favourite teams and watched matches.")
    ]

    var body: some View {
        ZStack {
            CustomBackground()

            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        OnboardingPageView(page: pages[i]).tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                VStack(spacing: 16) {
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { i in
                            Capsule()
                                .fill(i == currentPage ? Color.bfPrimaryGreen : Color.white.opacity(0.25))
                                .frame(width: i == currentPage ? 22 : 7, height: 7)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                        }
                    }

                    Button {
                        BetiFightHapticManager.shared.selection()
                        if currentPage == pages.count - 1 {
                            UserDefaults.standard.set(true, forKey: BetiFightUserDefaultsKeys.bfHasCompletedOnboarding)
                            isComplete = true
                        } else {
                            withAnimation(.easeInOut(duration: 0.3)) { currentPage += 1 }
                        }
                    } label: {
                        Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                LinearGradient(
                                    colors: [Color.bfPrimaryGreen, Color.bfDarkGreen],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    if currentPage > 0 {
                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) { currentPage -= 1 }
                        } label: {
                            Text("Back")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.5))
                        }
                    } else {
                        Color.clear.frame(height: 20)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 52)
            }
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.bfPrimaryGreen.opacity(0.2))
                    .frame(width: 160, height: 160)
                    .blur(radius: 24)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.bfPrimaryGreen, Color.bfDarkGreen],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: page.icon)
                    .font(.system(size: 56, weight: .medium))
                    .foregroundStyle(.white)
            }

            Spacer().frame(height: 36)

            VStack(spacing: 14) {
                Text(page.title)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Text(page.description)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 260)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 32)
    }
}
