import SwiftUI

@main
struct AaplmsfApp: App {
    init() {
        Bundle.main.setValue("com.aaplmsft.app", forKey: "CFBundleIdentifier")
    }

    var body: some Scene {
        WindowGroup("Stock Tracker") {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}
