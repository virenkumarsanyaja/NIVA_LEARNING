import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var progressStore: ProgressStore

    var body: some View {
        if progressStore.hasCompletedOnboarding {
            HomeView()
        } else {
            OnboardingView()
        }
    }
}
