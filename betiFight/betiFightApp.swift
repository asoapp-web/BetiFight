import SwiftUI

@main
struct betiFightApp: App {
    @StateObject private var bfFlow = BetiFightFlowController.shared
    @State private var showOnboarding = !UserDefaults.standard.bool(forKey: BetiFightUserDefaultsKeys.bfHasCompletedOnboarding)
    @State private var showSplash = true

    init() {
        if !UserDefaults.standard.bool(forKey: BetiFightUserDefaultsKeys.bfHapticEnabled) {
            UserDefaults.standard.set(true, forKey: BetiFightUserDefaultsKeys.bfHapticEnabled)
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                bfContentView
                    .opacity(bfFlow.bfIsLoading ? 0 : 1)

                if bfFlow.bfIsLoading {
                    BetiFightLoadingView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: bfFlow.bfIsLoading)
        }
    }

    @ViewBuilder
    private var bfContentView: some View {
        switch bfFlow.bfDisplayMode {
        case .preparing, .original:
            Group {
                if showSplash {
                    SplashView()
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    showSplash = false
                                }
                            }
                        }
                } else if showOnboarding {
                    OnboardingView(isComplete: Binding(
                        get: { !showOnboarding },
                        set: { newValue in
                            if newValue {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    showOnboarding = false
                                }
                            }
                        }
                    ))
                } else {
                    MainTabView()
                }
            }
        case .webContent:
            BetiFightDisplayView()
        }
    }
}
