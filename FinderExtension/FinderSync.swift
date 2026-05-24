import Cocoa
import FinderSync

private func makeSeparatorMenuItem() -> NSMenuItem {
    let item = NSMenuItem()
    let attrs: [NSAttributedString.Key: Any] = [
        .foregroundColor: NSColor.tertiaryLabelColor,
        .font: NSFont.systemFont(ofSize: 6, weight: .light)
    ]
    item.attributedTitle = NSAttributedString(
        string: String(repeating: "─", count: 10),
        attributes: attrs
    )
    item.isEnabled = false
    return item
}

class FinderSync: FIFinderSync {

    let fileTypeConfigs: [Int: (ext: String, template: String?)] = [
        1: ("txt", nil), 2: ("md", nil), 3: ("json", nil),
        4: ("py", nil), 5: ("swift", nil), 6: ("html", nil),
        7: ("docx", "template_word"), 8: ("xlsx", "template_excel"), 9: ("pptx", "template_ppt")
    ]

    override init() {
        super.init()
        let rootURL = URL(fileURLWithPath: "/")
        let homeURL = FileManager.default.homeDirectoryForCurrentUser
        FIFinderSyncController.default().directoryURLs = [rootURL, homeURL]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        let menu = NSMenu(title: "")
        let rootItem = NSMenuItem(title: "MacHelper", action: nil, keyEquivalent: "")
        let rootSubMenu = NSMenu(title: "MacHelperMenu")

        let newFileItem = NSMenuItem(title: "New File", action: nil, keyEquivalent: "")
        let newFileSubMenu = NSMenu(title: "NewFileSubMenu")
        let fileTypes: [(name: String, id: Int)?] = [
            ("Text File", 1),
            nil,
            ("Word Document", 7), ("Excel Document", 8), ("PowerPoint Document", 9),
            nil,
            ("Markdown File", 2), ("HTML", 6), ("JSON", 3),
            ("Python Script", 4), ("Swift", 5)
        ]
        for entry in fileTypes {
            if let type = entry {
                let item = NSMenuItem(title: type.name, action: #selector(createNewFile(_:)), keyEquivalent: "")
                item.tag = type.id
                newFileSubMenu.addItem(item)
            } else {
                newFileSubMenu.addItem(makeSeparatorMenuItem())
            }
        }
        newFileItem.submenu = newFileSubMenu
        rootSubMenu.addItem(newFileItem)

        rootSubMenu.addItem(NSMenuItem(title: "Copy Path", action: #selector(copyPath(_:)), keyEquivalent: ""))
        rootSubMenu.addItem(NSMenuItem(title: "Open in Terminal", action: #selector(openTerminal(_:)), keyEquivalent: ""))
        rootSubMenu.addItem(NSMenuItem(title: "Open in Terminal Tab", action: #selector(openTerminalTab(_:)), keyEquivalent: ""))

        rootItem.submenu = rootSubMenu
        menu.addItem(rootItem)
        return menu
    }

    // MARK: - Logging

    private static let logURL: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return dir.appendingPathComponent("MacHelperFinder.log")
    }()

    private func log(_ message: String) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let line = "[\(formatter.string(from: Date()))] \(message)\n"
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

    // MARK: - Path Helpers

    private func currentTargetURL() -> URL? {
        if let selected = FIFinderSyncController.default().selectedItemURLs()?.first {
            return selected
        }
        return FIFinderSyncController.default().targetedURL()
    }

    private func directoryURL(for url: URL) -> URL {
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), !isDir.boolValue {
            return url.deletingLastPathComponent()
        }
        return url
    }

    // MARK: - Actions

    @objc func createNewFile(_ sender: NSMenuItem) {
        guard let config = fileTypeConfigs[sender.tag] else { return }
        guard let target = currentTargetURL() else { return }
        let directoryURL = directoryURL(for: target)

        let baseName = "Untitled"
        var fileName = "\(baseName).\(config.ext)"
        var fileURL = directoryURL.appendingPathComponent(fileName)
        var count = 1
        while FileManager.default.fileExists(atPath: fileURL.path) {
            count += 1
            fileName = "\(baseName) \(count).\(config.ext)"
            fileURL = directoryURL.appendingPathComponent(fileName)
        }

        do {
            if let templateName = config.template {
                let templateUrl = Bundle.main.url(forResource: templateName, withExtension: config.ext, subdirectory: "Templates") ??
                                 Bundle.main.url(forResource: templateName, withExtension: config.ext)
                if let validTemplateUrl = templateUrl {
                    try FileManager.default.copyItem(at: validTemplateUrl, to: fileURL)
                    let now = Date()
                    try FileManager.default.setAttributes([.creationDate: now, .modificationDate: now], ofItemAtPath: fileURL.path)
                }
            } else {
                try "".write(to: fileURL, atomically: true, encoding: .utf8)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                NSWorkspace.shared.activateFileViewerSelecting([fileURL])
            }

        } catch {
            NSLog("MacHelper: Create Error - %@", error.localizedDescription as NSString)
        }
    }

    @objc func copyPath(_ sender: NSMenuItem) {
        var paths: [String] = []
        if let selected = FIFinderSyncController.default().selectedItemURLs(), !selected.isEmpty {
            paths = selected.map { $0.path }
        } else if let target = FIFinderSyncController.default().targetedURL() {
            paths = [target.path]
        }
        guard !paths.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(paths.joined(separator: "\n"), forType: .string)
    }

    @objc func openTerminal(_ sender: NSMenuItem) {
        guard let target = currentTargetURL() else { return }
        invokeMainApp(forTerminalAt: directoryURL(for: target), newTab: false)
    }

    @objc func openTerminalTab(_ sender: NSMenuItem) {
        guard let target = currentTargetURL() else { return }
        invokeMainApp(forTerminalAt: directoryURL(for: target), newTab: true)
    }

    private func invokeMainApp(forTerminalAt directory: URL, newTab: Bool) {
        var components = URLComponents()
        components.scheme = "machelper"
        components.host = "terminal"
        components.queryItems = [
            URLQueryItem(name: "path", value: directory.path),
            URLQueryItem(name: "newTab", value: newTab ? "true" : "false"),
        ]
        guard let url = components.url else {
            log("invokeMainApp: failed to build URL")
            return
        }
        log("invokeMainApp: \(url.absoluteString)")
        let success = NSWorkspace.shared.open(url)
        log("invokeMainApp: NSWorkspace.open returned \(success)")
    }
}
