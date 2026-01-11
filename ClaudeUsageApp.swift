import SwiftUI

@main
struct ClaudeUsageApp: App {
    // Using AppDelegate to manage the status bar item
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // We don't need a main window, so we use Settings scene
        // The main functionality is in the menu bar.
        Settings {
            EmptyView()
        }
    }
}
