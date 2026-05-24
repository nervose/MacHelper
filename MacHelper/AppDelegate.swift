import AppKit
import Foundation

final class AppDelegate: NSObject, NSApplicationDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        log("applicationDidFinishLaunching")
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        log("application(_:open:) received \(urls.count) url(s)")
        guard !urls.isEmpty else { return }
        NSApp.setActivationPolicy(.accessory)
        for url in urls {
            URLActionHandler.handle(url)
        }
        hideMainWindow()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        log("applicationShouldHandleReopen hasVisibleWindows=\(flag)")
        if !flag {
            NSApp.setActivationPolicy(.regular)
            NSApp.activate(ignoringOtherApps: true)
            for window in NSApp.windows {
                window.makeKeyAndOrderFront(nil)
            }
        }
        return true
    }

    private func hideMainWindow() {
        DispatchQueue.main.async {
            for window in NSApplication.shared.windows {
                window.orderOut(nil)
            }
        }
    }

    // MARK: - Logging

    private static let logURL: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return dir.appendingPathComponent("MacHelperApp.log")
    }()

    private func log(_ message: String) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let line = "[\(formatter.string(from: Date()))] AppDelegate: \(message)\n"
        NSLog("MacHelper: %@", message as NSString)
        guard let data = line.data(using: .utf8) else { return }
        let url = Self.logURL
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url, options: .atomic)
        }
    }
}
