import SwiftUI
import ApplicationServices

struct ContentView: View {
    @State private var isAccessibilityEnabled = false
    @State private var isFullDiskAccessEnabled = false
    @State private var timer: Timer? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            HeaderView()
            
            VStack(alignment: .leading, spacing: 15) {
                PermissionRow(
                    title: "1. Enable Finder Extension",
                    description: "Required for the \"New File\" item to appear in the context menu",
                    icon: "puzzlepiece.extension",
                    status: nil,
                    action: openExtensionSettings
                )

                PermissionRow(
                    title: "2. Accessibility Access",
                    description: "Required to automatically enter \"Rename\" mode for new files",
                    icon: "keyboard",
                    status: isAccessibilityEnabled,
                    action: openAccessibilitySettings
                )

                PermissionRow(
                    title: "3. Full Disk Access",
                    description: "Ensures writes succeed in any location (Desktop, external drives, etc.)",
                    icon: "lock.shield",
                    status: isFullDiskAccessEnabled,
                    action: openFullDiskAccessSettings
                )
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor).opacity(0.5))
            .cornerRadius(12)
            
            Divider()
            
            Button(action: relaunchFinder) {
                Label("Restart Finder to apply changes", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            Text("Distribution tip: move this app into the \"Applications\" folder before launching")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(30)
        .frame(width: 480, height: 580)
        .onAppear {
            checkAllPermissions()
            timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
                checkAllPermissions()
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    func checkAllPermissions() {
        isAccessibilityEnabled = AXIsProcessTrusted()
        isFullDiskAccessEnabled = checkFullDiskAccess()
    }
    
    // Sandbox-compatible Full Disk Access probe: TCC.db is only readable
    // when the app has actually been granted Full Disk Access.
    func checkFullDiskAccess() -> Bool {
        let path = "/Library/Application Support/com.apple.TCC/TCC.db"
        return FileManager.default.isReadableFile(atPath: path)
    }
    
    func openExtensionSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences") {
            NSWorkspace.shared.open(url)
        }
    }
    
    func openAccessibilitySettings() {
        let urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        if let url = URL(string: urlString) { NSWorkspace.shared.open(url) }
    }
    
    func openFullDiskAccessSettings() {
        let urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        if let url = URL(string: urlString) { NSWorkspace.shared.open(url) }
    }
    
    func relaunchFinder() {
        let process = Process()
        process.launchPath = "/usr/bin/killall"
        process.arguments = ["Finder"]
        try? process.run()
    }
}

struct HeaderView: View {
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(Color.blue.opacity(0.1)).frame(width: 80, height: 80)
                Image(systemName: "macwindow.badge.plus").resizable().aspectRatio(contentMode: .fit).frame(width: 40, height: 40).foregroundColor(.blue)
            }
            Text("MacHelper Setup").font(.title2.bold())
            Text("Complete the setup for the best experience").font(.subheadline).foregroundColor(.secondary)
        }
    }
}

struct PermissionRow: View {
    let title: String; let description: String; let icon: String; let status: Bool?; let action: () -> Void
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon).font(.system(size: 20)).foregroundColor(.blue).frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .semibold))
                Text(description).font(.system(size: 11)).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            if let status = status {
                HStack(spacing: 4) {
                    Image(systemName: status ? "checkmark.circle.fill" : "xmark.circle.fill")
                    Text(status ? "Enabled" : "Disabled")
                }.font(.caption2).foregroundColor(status ? .green : .red)
            }
            Button(action: action) { Text("Open") }.buttonStyle(.bordered).controlSize(.small)
        }
    }
}
