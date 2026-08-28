import SwiftUI
import FionaKit

@main
struct FIONAApp: App {
    @StateObject private var environment = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(environment)
                .tint(Theme.primary)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var environment: AppEnvironment

    var body: some View {
        if environment.isAuthenticated {
            MainTabView()
                .transition(.opacity)
        } else {
            WelcomeView()
                .transition(.opacity)
        }
    }
}
