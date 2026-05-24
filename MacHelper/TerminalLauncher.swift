import AppKit
import Foundation

enum TerminalLauncher {
    enum App {
        case iTerm
        case terminal

        var bundleId: String {
            switch self {
            case .iTerm: return "com.googlecode.iterm2"
            case .terminal: return "com.apple.Terminal"
            }
        }
    }

    static func launch(at directory: URL, newTab: Bool) {
        let terminal = preferred()
        let escapedPath = directory.path
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        log("launch terminal=\(terminal.bundleId) newTab=\(newTab) path=\(directory.path)")

        let script: String
        switch terminal {
        case .iTerm:
            script = newTab ? iTermNewTabScript(path: escapedPath) : iTermNewWindowScript(path: escapedPath)
        case .terminal:
            script = newTab ? terminalNewTabScript(path: escapedPath) : terminalNewWindowScript(path: escapedPath)
        }

        guard let appleScript = NSAppleScript(source: script) else {
            log("NSAppleScript init failed")
            return
        }
        var error: NSDictionary?
        appleScript.executeAndReturnError(&error)
        if let error = error {
            log("AppleScript error: \(error)")
        } else {
            log("AppleScript ok")
        }
    }

    private static func preferred() -> App {
        if NSWorkspace.shared.urlForApplication(withBundleIdentifier: App.iTerm.bundleId) != nil {
            return .iTerm
        }
        return .terminal
    }

    private static func iTermNewWindowScript(path: String) -> String {
        return """
        tell application id "com.googlecode.iterm2"
            activate
            set newWindow to (create window with default profile)
            delay 0.2
            tell current session of newWindow
                write text "cd \\"\(path)\\""
            end tell
        end tell
        """
    }

    private static func iTermNewTabScript(path: String) -> String {
        return """
        tell application id "com.googlecode.iterm2"
            activate
            if (count of windows) is 0 then
                set targetWindow to (create window with default profile)
            else
                set targetWindow to current window
                tell targetWindow to create tab with default profile
            end if
            delay 0.2
            tell current session of targetWindow
                write text "cd \\"\(path)\\""
            end tell
        end tell
        """
    }

    private static func terminalNewWindowScript(path: String) -> String {
        return """
        tell application "Terminal"
            activate
            do script "cd \\"\(path)\\""
        end tell
        """
    }

    private static func terminalNewTabScript(path: String) -> String {
        return """
        tell application "Terminal"
            activate
            if (count of windows) is 0 then
                do script "cd \\"\(path)\\""
            else
                tell application "System Events" to tell process "Terminal" to keystroke "t" using command down
                delay 0.2
                do script "cd \\"\(path)\\"" in selected tab of front window
            end if
        end tell
        """
    }

    // MARK: - Logging

    private static let logURL: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return dir.appendingPathComponent("MacHelperApp.log")
    }()

    private static func log(_ message: String) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let line = "[\(formatter.string(from: Date()))] TerminalLauncher: \(message)\n"
        NSLog("MacHelper: %@", message as NSString)
        guard let data = line.data(using: .utf8) else { return }
        let url = logURL
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url, options: .atomic)
        }
    }
}
