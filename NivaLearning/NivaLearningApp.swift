import SwiftUI

@main
struct NivaLearningApp: App {
    @State private var progressStore = ProgressStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(progressStore)
        }
    }
}
