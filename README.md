# MacHelper

macOS Finder context menu enhancement, similar to Easy New File.

> Verified on **macOS Tahoe (26.x)**. Earlier macOS versions are not actively tested.

## Features

Right-click in Finder → MacHelper:

- **New File**: Text / Word / Excel / PowerPoint / Markdown / HTML / JSON / Python / Swift (Office types support custom templates)
- **Copy Path**: Writes the selected items' (or current directory's) path to the pasteboard — newline-separated when multiple items are selected
- **Open in Terminal**: Opens a new terminal window at the current directory (auto-detects iTerm / Terminal)
- **Open in Terminal Tab**: Opens a new terminal tab at the current directory

The main app provides a small setup window with permission status and a one-tap "Restart Finder" button.

## Installation

### Option 1: Download from Releases

1. Download `MacHelper_v1.0.zip` from the [Releases](../../releases) page.
2. Unzip and move `MacHelper.app` into your `/Applications` folder.
3. Launch `MacHelper.app`.

> If macOS blocks the app on first launch ("can't be opened because Apple cannot check it for malicious software"), right-click the app → **Open**, then confirm. Alternatively, run `xattr -cr /Applications/MacHelper.app` in Terminal.

### Option 2: Build from Source

Requirements: macOS, Xcode 15+ command-line tools.

```bash
git clone <repo-url> mac-helper
cd mac-helper
make build
```

The build produces `MacHelper_v1.0.zip` in the project root. Unzip and move `MacHelper.app` into `/Applications`.

## Setup

After launching `MacHelper.app` for the first time, complete the three steps shown in the window:

1. **Enable Finder Extension** — opens System Settings → Extensions; turn on **MacHelper** under Finder Extensions. The right-click menu will not appear until this is enabled.
2. **Accessibility Access** — opens System Settings → Privacy & Security → Accessibility; turn on **MacHelper**. Required so newly created files automatically enter rename mode.
3. **Full Disk Access** — opens System Settings → Privacy & Security → Full Disk Access; turn on **MacHelper**. Required to write in any location (Desktop, external drives, etc.).

After enabling the Finder extension, click **Restart Finder to apply changes**.

The first time you use **Open in Terminal**, macOS will surface a TCC prompt asking for permission to control Terminal or iTerm — allow it.

## Custom Office Templates

Office types (Word / Excel / PowerPoint) are created by copying a bundled template file. To customize the templates, see [DEVELOPMENT.md](./DEVELOPMENT.md#custom-templates).

## Development

Architecture notes, known platform gotchas, and maintenance commands live in [DEVELOPMENT.md](./DEVELOPMENT.md).
