import SwiftUI

struct ContentView: View {
    @Environment(ProgressStore.self) private var progressStore

    var body: some View {
        if progressStore.hasCompletedOnboarding {
            HomeView()
        } else {
            OnboardingView()
        }
    }
}
