# Development

## Project Layout

```
MacHelper/                 # Main app target (sandbox=NO)
FinderExtension/           # FinderSync extension (sandbox=YES)
FinderExtension/Templates/ # Office templates bundled into the extension
MacHelper.xcodeproj/
build.sh                   # Universal-binary build + zip packaging
Makefile                   # Wraps build.sh
```

## Building

```bash
# Build a universal (arm64 + x86_64) release zip
make build

# Remove local archives, zips, and exports
make clean
```

To iterate inside Xcode, open `MacHelper.xcodeproj` and hit Cmd+R. Both the main app and the FinderExtension target build together.

## Architecture

```
[Finder] → [FinderExtension(sandbox=YES)]
              ↓ NSWorkspace.open("machelper://...")
           [MacHelper.app(sandbox=NO)] → NSAppleScript → [iTerm / Terminal]
```

The extension only builds the context menu and emits a URL. Anything that needs TCC authorization (Apple Events to Terminal / iTerm, file writes outside the container) is proxied to the non-sandboxed main app via a `machelper://` URL.

## Known Gotchas

### The FinderSync extension must have sandbox=YES

`pluginkit` rejects non-sandboxed `com.apple.FinderSync` extensions (log: `pkd: rejecting; plug-ins must be sandboxed`). `pluginkit -m -p com.apple.FinderSync` will not list it, the context menu will not appear, and there is no explicit error.

### A sandboxed extension cannot show TCC prompts

A sandboxed extension is a headless XPC service; outgoing Apple Events return `-1743 errAEEventNotPermitted` **without** ever surfacing an authorization prompt. Entitlements like `com.apple.security.temporary-exception.apple-events` are only honored for App Store signed apps and have no effect on developer-signed builds. Every AppleScript call must be proxied to the non-sandboxed main app.

### The main app's Info.plist must declare NSAppleEventsUsageDescription

Otherwise macOS silently denies Apple Events and the TCC prompt never appears. Once silently denied, run `tccutil reset AppleEvents com.nervose.MacHelper` to reset.

### Only one URL dispatch path can be live at a time

`SwiftUI .onOpenURL`, `NSApplicationDelegate.application(_:open:)`, and a self-registered `NSAppleEventManager.setEventHandler` will fight each other if all are wired up — one of them swallows the URL and the others receive empty arrays. This project uses `application(_:open:)` only.

### Hiding the main window when launched via URL

As soon as the URL arrives we call `NSApp.setActivationPolicy(.accessory)` and `orderOut(nil)` every window. `applicationShouldHandleReopen` restores `.regular` and shows the main view when the user reactivates via the Dock. A brief flash is still visible; eliminating it entirely would require `LSUIElement=true` and a menu-bar-icon-based entry point.

### Launch Services always reactivates the running instance

While the old process is still in memory, the new binary on disk is not launched and the URL goes to the old process. The Xcode debugger holds the process, so `kill -9` is ineffective — you have to use Xcode's Stop button. Regular users will not run two copies at once.

### FinderSync menus cannot use custom NSView

The NSMenu returned from `FIFinderSync.menu(for:)` is serialized over XPC to Finder; `NSMenuItem.view` does not serialize and falls back to the default text at runtime (showing "NSMenuItem").

### macOS 26 renders submenu separators as blank rows

`NSMenuItem.separator()` only draws blank space inside a FinderSync submenu, with no rule line. The current workaround uses `attributedTitle` with the Unicode `─` character in a light gray, small font to fake a separator.

## Maintenance Commands

```bash
# Has pluginkit accepted the extension?
pluginkit -m -p com.apple.FinderSync | grep com.nervose.MacHelper

# Find the reason pkd rejected it
log show --predicate 'process == "pkd"' --info --last 5m | grep -i machelper

# Inspect the entitlements that actually shipped
codesign -d --entitlements - <DerivedData>/.../FinderExtension.appex

# Reset TCC AppleEvents authorization
tccutil reset AppleEvents com.nervose.MacHelper

# Restart Finder (after menu disappears or code changes)
killall Finder

# Tail main app / extension logs
tail -f ~/Library/Caches/MacHelperApp.log
tail -f ~/Library/Containers/com.nervose.MacHelper.FinderExtension/Data/Library/Caches/MacHelperFinder.log
```

## Custom Templates

Drop `template_word.docx` / `template_excel.xlsx` / `template_ppt.pptx` under `FinderExtension/Templates/` and add them to the `FinderExtension` target in Xcode. The mapping between menu items and template files lives in `FinderExtension/FinderSync.swift` (`fileTypeConfigs`).
