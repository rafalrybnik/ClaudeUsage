import SwiftUI
import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    var timer: Timer?

    private lazy var contentView: ContentView = {
        return ContentView()
    }()

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Create the status item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "c.circle", accessibilityDescription: "Claude Usage")
            button.action = #selector(togglePopover(_:))
        }

        // Create the popover
        let popover = NSPopover()
        popover.contentSize = NSSize(width: 350, height: 300)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: contentView)
        self.popover = popover

        // Schedule a timer to fetch usage data every 30 minutes
        timer = Timer.scheduledTimer(withTimeInterval: 1800, repeats: true) { [weak self] _ in
            self?.fetchUsage()
        }
    }

    @objc func togglePopover(_ sender: AnyObject?) {
        if let button = statusItem?.button {
            if popover?.isShown == true {
                popover?.performClose(sender)
            } else {
                popover?.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }

    @objc func fetchUsage() {
        contentView.fetchUsage()
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Invalidate the timer when the application terminates
        timer?.invalidate()
    }
}
