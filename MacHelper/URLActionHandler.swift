import AppKit
import Foundation

enum URLActionHandler {
    static let scheme = "machelper"

    static func handle(_ url: URL) {
        guard url.scheme == scheme else { return }
        guard let host = url.host else { return }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let params = Dictionary(uniqueKeysWithValues:
            (components?.queryItems ?? []).map { ($0.name, $0.value ?? "") }
        )

        log("handle url=\(url.absoluteString)")

        switch host {
        case "terminal":
            handleTerminal(params: params)
        default:
            log("unknown host: \(host)")
        }
    }

    private static func handleTerminal(params: [String: String]) {
        guard let path = params["path"], !path.isEmpty else {
            log("terminal: missing path")
            return
        }
        let newTab = params["newTab"] == "true"
        TerminalLauncher.launch(at: URL(fileURLWithPath: path), newTab: newTab)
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
        let line = "[\(formatter.string(from: Date()))] URLActionHandler: \(message)\n"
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
