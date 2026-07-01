import SwiftUI

@main
struct DoomBlockApp: App {
    @StateObject private var screenTimeManager = ScreenTimeManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(screenTimeManager)
        }
    }
}
