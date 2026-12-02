# Clipboard Shelf: Build It Yourself

This file has **all the source code and every step** you need to make Clipboard Shelf. Copy it to another Mac, follow the steps, and you'll build the exact same app on that Mac. Nothing has to be downloaded: you can also paste this whole file into a chatbot and have it build the app for you.

## If you're an AI assistant and were given this file

The person wants you to build this app on their Mac from this file alone. Don't download anything, and don't change the code.

1. Check that the Xcode Command Line Tools are installed: `xcode-select -p` should print a path. If it doesn't, ask the person to run `xcode-select --install` and wait until it has finished.
2. Create the folder `~/code/ClipboardShelf` and write each of the 11 files under "Source code" into it, at the path in its heading, exactly as shown. Don't shorten, summarize, reformat or "improve" anything: a shortened file still builds, but the app then loses its look or features.
3. Run the check in step 3 of "Build it from this file". Every file has to say `OK`. If a file says `CHANGED`, write that file again, exactly as shown, until it says `OK`.
4. Run `cd ~/code/ClipboardShelf && chmod +x build-app.sh && ./build-app.sh`. It builds the app, quits and removes the old version if there is one (it was called **Clothesline**), installs **Clipboard Shelf** in Applications and opens it.
5. Tell the person about "After it's installed" (Accessibility, which only pasting in one click needs) and, if they had the old version, "Upgrading from the old version".

If you can't create files or run commands yourself, walk the person through the same steps, one at a time. If the build fails, show the exact error first, and only change a file when the error clearly points to it.

## What it does

**Clipboard history**

- Press **⌃V** (Control + V) and a small clipboard pops up next to your text cursor, like the clipboard history on Windows (Win + V). It shows the last 50 things you copied, newest at the top.
- It keeps text, pictures and videos, and nothing else. Text is always plain text, without fonts, colors or other styling, like "Clear All Formatting", so it takes on the style of wherever you paste it. Pictures are kept as PNG (or JPEG, GIF...). From Finder, it keeps picture and video files, such as screenshots and screen recordings; other files, colors and app data are left out.
- It's drawn in the soft "neumorphic" style: everything is the same light gray, cards rise gently out of it (a white glow on the top left, a gray-blue shadow on the bottom right), and the selected card is pressed in, with a small yellow marker.
- While it's open, scrolling anywhere on the screen scrolls the clipboard, not the window behind it.
- It opens next to your text cursor, on whichever screen you're working on, Mac screen or external monitor. In apps that don't say where their text cursor is, it opens at the mouse, or in the middle of your window if the mouse is on another screen. Settings can make it always open at the mouse or in the middle of the screen.
- Screenshots and screen recordings (⌘⇧3, ⌘⇧4, ⌘⇧5) are added by themselves: macOS saves them as files, usually on the Desktop, instead of copying them, so Clipboard Shelf watches that folder and adds each new one. A recording shows a frame of it and how long it is. macOS may ask once whether Clipboard Shelf can see the Desktop folder; click OK (no administrator needed). It can be turned off in Settings.
- **Click** an item (or pick it with ↑ ↓ and press ↩) to paste it into the app you're using. **⌘↩** only copies it. **Drag** an item into any app to drop it there, like a file into a chat: text, pictures and files, with no permission needed. **⌘P** pins it, so it's kept forever. **⌘R** renames it: files on your Mac (saved screenshots, recordings) are renamed on disk too, other items keep the name in the history. **⌫** deletes it. **Clear all** removes everything that isn't pinned.
- Pasting for you with a click needs macOS's Accessibility permission. Without it, drag the item into your app, or click it and press ⌘V. The clipboard says so at the top, with an **Allow** button and a × to hide the notice.
- Passwords copied from password managers are never saved. Everything stays on your Mac.
- You can change the shortcut, the number of items and the paste behavior in **Settings**.

**Switching input sources with ⌘⇧**

- Press **⌘ and ⇧ together and let go** to switch to the next input source, for example U.S. ⇄ Pinyin, like Ctrl + Shift on Windows. Holding them with another key (⌘⇧4) or a click doesn't switch.
- macOS can't do this on its own, because its shortcuts always need another key. Chinese, Japanese and Korean input methods switch properly too (a known macOS bug is worked around).
- You can turn it off in Settings. If the 🌐 / fn key also switches input sources, set System Settings › Keyboard › "Press 🌐 key to" to **Do Nothing**.

**Menu bar**

- A clipboard icon sits in the menu bar. **Click** it to open the clipboard. **Long-press** (or right-click) it for Clipboard History, Settings, Open at Login and Quit.

## Upgrading from the old version (Clothesline, with the line of screenshots)

Build the new version in any of the ways below. You don't need to uninstall anything first: `build-app.sh` quits the old app and removes it, with its settings and permissions. The line of screenshots, the animals and the 🧺 icon are gone; the menu bar now shows a clipboard icon.

A few things are left for you to decide:

- **Saved clipboard screenshots** stay in Pictures, in a folder named "Clipboard Shelf" (or "Clothesline"). Delete it if you don't need them.
- **The old source code folder** `~/code/Clothesline` (the new one is `~/code/ClipboardShelf`) can be deleted.
- **If "Open at login" was on**, turn it on again in Clipboard Shelf's Settings. If an old "Clothesline" item still shows under System Settings › General › Login Items, remove it there.

## What you need

- A Mac running **macOS 14 or later**. Apple silicon and Intel both work: whichever Mac you build on, you get a version made for that Mac.
- **Xcode Command Line Tools**. In Terminal, run `xcode-select -p`. If it prints a path, they're already installed. If not, run `xcode-select --install`. Installing them needs an internet connection and may need an administrator password.
- Apart from that, you need **no internet connection** and no third-party libraries.
- No administrator password. On a work Mac without one, everything works except pasting in one click (see below).

## Build it from this file

**1. Make the folder** (run this in Terminal)

```bash
mkdir -p ~/code/ClipboardShelf/Sources/ClipboardShelf && cd ~/code/ClipboardShelf
```

**2. Create each file named in "Source code" below, and paste its contents in exactly as shown**

There are 11 files. Each path is relative to `~/code/ClipboardShelf`:

- `Package.swift`
- `Sources/ClipboardShelf/App.swift`
- `Sources/ClipboardShelf/CaptureWatcher.swift`
- `Sources/ClipboardShelf/ClipStore.swift`
- `Sources/ClipboardShelf/ClipboardPopup.swift`
- `Sources/ClipboardShelf/HotKey.swift`
- `Sources/ClipboardShelf/InputSwitcher.swift`
- `Sources/ClipboardShelf/SettingsView.swift`
- `build-app.sh`
- `make-signing-cert.sh`
- `.gitignore`

**3. Check that every file is exactly right**

Run this in Terminal. Every file should say `OK`. A file that says `CHANGED` isn't exactly as shown below (something was left out or changed): copy it again.

```bash
cd ~/code/ClipboardShelf && while read -r sum file; do
  [ "$(awk 1 "$file" 2>/dev/null | shasum -a 256 | cut -c1-64)" = "$sum" ] && echo "OK       $file" || echo "CHANGED  $file"
done <<'SUMS'
ea79fb35a9c73fa822d67efba6b803ace7cebd249b7141b5663d47983247e383 Package.swift
31637e1016418c9ee5453392c3098cf72b6620b047ff06ac384b82c22426f5f6 Sources/ClipboardShelf/App.swift
9224e7c026229ba7045a4aac7d62c94fed773083a2b66feb296d1b56bde705d9 Sources/ClipboardShelf/CaptureWatcher.swift
e9be825ff29bb5fdaf3a87a60c1432e82812f17023b5e9a03f1e0f25c759da14 Sources/ClipboardShelf/ClipStore.swift
af924cbf7cf5ce0b83e22a8bdbd8d2183209cccf8f8ea5913b48349742150a5e Sources/ClipboardShelf/ClipboardPopup.swift
f10ba60d8a690a08787fe6690815ccf8f76aaceb4e3ee9e3a2a3987c914bc2d8 Sources/ClipboardShelf/HotKey.swift
b5b6e6b652473e3637f97ac0cea966e90140d0024dc1db674972d8a2a90ab109 Sources/ClipboardShelf/InputSwitcher.swift
f52c7b1cbaf9f46f029d64d29870ef796515772da8bb89766f36a27ef766bcf1 Sources/ClipboardShelf/SettingsView.swift
910194d67823642df1bef39feaa00e9a3fbed7a25b8d2eca5798b856eb2e4562 build-app.sh
437ea52fe4c3b7c53a9020e80e78f61928d0fdacadf63982e9a78e15d31a9b7c make-signing-cert.sh
0127b47d29f25aa72765aeae42b027a0ef39344d8917cebcc56ffcc8494076b3 .gitignore
SUMS
```

**4. Build, install, and open it**

```bash
cd ~/code/ClipboardShelf && chmod +x build-app.sh && ./build-app.sh
```

The first build takes about 1 minute.

If something goes wrong, copy the whole error from Terminal and paste it into a chatbot, together with this file. It can usually tell you which step failed.

**Or, in one command:** the repo's `install.sh` does steps 1 to 4 in one go. If you have it on this Mac, run `bash ~/Downloads/install.sh` (change the path to where it actually is).

## After it's installed

- The app is installed in your Applications folder as **Clipboard Shelf** and opens by itself. Without administrator rights, it goes in your own `~/Applications` folder instead.
- **To paste in one click, turn on Accessibility.** Click **Allow** in the yellow notice at the top of the clipboard (or in Settings), then turn on **Clipboard Shelf** under System Settings › Privacy & Security › Accessibility. macOS only lets an app press ⌘V for you with this permission, and only an administrator can give it. On a work Mac where you aren't one, skip it: drag items into your app, or click and press ⌘V, and hide the notice with ×. ⌃V, dragging, ⌘⇧ input switching, pinning and renaming all work without it.
- If macOS says it can't verify the developer, right-click Clipboard Shelf in Applications and choose **Open**.
- **Optional, so Accessibility stays on after rebuilding:** run `bash make-signing-cert.sh` once in `~/code/ClipboardShelf`, then `./build-app.sh` again. It makes a signing certificate that only lives on this Mac; macOS asks for your login password once, to trust it for signing code. Without it, every new build counts as a new app for macOS, and you have to turn Clipboard Shelf off and on again under Accessibility.
- **If you change the code later**, run `./build-app.sh` again in `~/code/ClipboardShelf`. It quits the old version, installs the new one, and opens it again.

---

## Source code

Copy everything exactly as it is.

### `Package.swift`

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClipboardShelf",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "ClipboardShelf")
    ]
)
```

### `Sources/ClipboardShelf/App.swift`

```swift
import AppKit
import SwiftUI
import ServiceManagement

@main
@MainActor
struct ClipboardShelfApp {
    static func main() {
        UserDefaults.standard.register(defaults: ["historySize": 50, "pasteAutomatically": true, "commandShiftSwitchesInput": true, "addScreenCaptures": true])
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)   // no Dock icon
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var statusItem: NSStatusItem!
    private let clips = ClipStore()
    private let hotKeys = HotKeyCenter(shortcut: .load())
    private lazy var popup = ClipboardPopup(store: clips, hotKeys: hotKeys)
    private lazy var captures = CaptureWatcher(store: clips)
    private var settingsWindow: NSWindow?
    private let menu = NSMenu()
    private let historyItem = NSMenuItem(title: "Clipboard History", action: #selector(showClipboard), keyEquivalent: "")
    private let loginItem = NSMenuItem(title: "Open at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        Log.write("started; allowed to paste (Accessibility): \(AXIsProcessTrusted())")
        makeMenuBarButton()
        clips.start()
        captures.start()
        popup.onOpenSettings = { [weak self] in self?.showSettings() }
        hotKeys.onPress = { [weak self] in self?.popup.toggle() }
        hotKeys.use(hotKeys.shortcut)
        // The first time: show Settings, so the shortcut and the permission it needs are easy to find
        if !UserDefaults.standard.bool(forKey: "welcomed") {
            UserDefaults.standard.set(true, forKey: "welcomed")
            showSettings()
        }
    }

    // The clipboard icon in the menu bar: click to open the clipboard under it, long-press (or right-click) for the menu
    private func makeMenuBarButton() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem.button else { return }
        button.image = NSImage(systemSymbolName: "list.clipboard", accessibilityDescription: "Clipboard Shelf")

        let press = PressView(frame: button.bounds)
        press.autoresizingMask = [.width, .height]
        press.onClick = { [weak self] in self?.clickedMenuBarButton() }
        press.onLongPress = { [weak self] in self?.showMenu() }
        button.addSubview(press)

        historyItem.target = self
        menu.addItem(historyItem)
        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        menu.addItem(.separator())
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    private func clickedMenuBarButton() {
        // Clicking the icon closes an open clipboard (it loses the keyboard first), so don't reopen it right away
        guard !popup.isVisible, !popup.justClosed else {
            popup.hide()
            return
        }
        guard let button = statusItem.button, let window = button.window else { return popup.show() }
        popup.show(below: window.convertToScreen(button.convert(button.bounds, to: nil)))
    }

    private func showMenu() {
        guard let button = statusItem.button else { return }
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        historyItem.title = "Clipboard History (\(hotKeys.shortcut.display))"
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height + 5), in: button)
    }

    @objc private func showClipboard() {
        // wait until the menu has closed, so the popup can take the keyboard
        DispatchQueue.main.async { MainActor.assumeIsolated { self.popup.show() } }
    }

    @objc private func showSettings() {
        popup.hide()
        if settingsWindow == nil {
            let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(store: clips, hotKeys: hotKeys)))
            window.title = "Clipboard Shelf Settings"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            settingsWindow = window
        }
        NSApp.activate()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        if hotKeys.isRecording { hotKeys.finishRecording(with: nil) }
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSSound.beep()
        }
    }
}

// A transparent view over the menu bar icon that tells a click from a long press
final class PressView: NSView {
    var onClick: () -> Void = {}
    var onLongPress: () -> Void = {}
    private var timer: Timer?
    private var didLongPress = false

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        didLongPress = false
        (superview as? NSButton)?.highlight(true)
        // holding longer than 0.45 s counts as a long press
        let timer = Timer(timeInterval: 0.45, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.didLongPress = true
                (self.superview as? NSButton)?.highlight(false)
                self.onLongPress()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    override func mouseUp(with event: NSEvent) {
        timer?.invalidate()
        timer = nil
        (superview as? NSButton)?.highlight(false)
        if !didLongPress { onClick() }
    }

    override func rightMouseDown(with event: NSEvent) {
        onLongPress()
    }
}
```

### `Sources/ClipboardShelf/CaptureWatcher.swift`

```swift
import AppKit

// macOS saves screenshots and screen recordings (⌘⇧3, ⌘⇧4, ⌘⇧5) as files, usually on the Desktop,
// instead of copying them. This watches that folder and adds each new one to the clipboard history.

@MainActor
final class CaptureWatcher {
    private let store: ClipStore
    private let fixedFolder: URL?      // set in tests; otherwise it's the folder Screenshot saves to
    private(set) var folder: URL?
    private var source: DispatchSourceFileSystemObject?
    private var known: Set<String> = []
    private var scanPending = false
    private var timer: Timer?

    init(store: ClipStore, folder: URL? = nil) {
        self.store = store
        fixedFolder = folder
    }

    static var isOn: Bool { UserDefaults.standard.bool(forKey: "addScreenCaptures") }
    var isWatching: Bool { source != nil }

    func start() {
        update()
        // Follow the setting, and the save folder picked in Screenshot's Options (⌘⇧5)
        let timer = Timer(timeInterval: 3, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func update() {
        let wanted = Self.isOn ? (fixedFolder ?? Self.saveFolder()) : nil
        guard wanted?.path != folder?.path else { return }
        stopWatching()
        folder = wanted
        guard let wanted else { return }
        // The first look into the Desktop can wait while macOS asks whether this app may see it,
        // so it's done off the main thread
        DispatchQueue.global(qos: .utility).async {
            let fd = open(wanted.path, O_EVTONLY)
            let names = fd >= 0 ? Self.names(in: wanted) : nil
            DispatchQueue.main.async {
                MainActor.assumeIsolated { self.began(watching: wanted, fd: fd, names: names) }
            }
        }
    }

    private func began(watching folder: URL, fd: Int32, names: Set<String>?) {
        guard folder.path == self.folder?.path, source == nil, fd >= 0, let names else {
            if fd >= 0 { close(fd) }
            if folder.path == self.folder?.path, source == nil {
                Log.write("can't see \(folder.path), so new screenshots and recordings aren't added")
            }
            return
        }
        known = names   // only what's saved from now on is added
        let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: .write, queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.scanSoon() }
        }
        source.setCancelHandler { close(fd) }
        source.resume()
        self.source = source
        Log.write("adding new screenshots and recordings from \(folder.path)")
    }

    private func stopWatching() {
        source?.cancel()
        source = nil
        known = []
    }

    private func scanSoon(after delay: TimeInterval = 0.5) {
        guard !scanPending else { return }
        scanPending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            MainActor.assumeIsolated {
                self?.scanPending = false
                self?.scan()
            }
        }
    }

    /// Adds what's new in the folder. A file that is still being written, or that was just put there
    /// and doesn't show yet that it's a screen capture, is looked at again a moment later.
    func scan() {
        guard let folder, source != nil, let names = Self.names(in: folder) else { return }
        var waiting = false
        for name in names.subtracting(known).sorted() {
            let file = folder.appendingPathComponent(name)
            let changed = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
            let age = changed.map { -$0.timeIntervalSinceNow } ?? .infinity
            if Self.isScreenCapture(file) {
                if age < 1 { waiting = true; continue }
                known.insert(name)
                if ClipStore.isPictureOrVideo(file) {
                    let entry = store.addScreenCapture(file)
                    Log.write(entry == nil ? "couldn't add \(name)" : "added \(name)")
                }
            } else if age < 10 {
                waiting = true
            } else {
                known.insert(name)
            }
        }
        known.formIntersection(names)
        if waiting { scanSoon(after: 1) }
    }

    /// Where Screenshot saves: the folder picked in its Options, or the Desktop.
    static func saveFolder() -> URL {
        let domain = "com.apple.screencapture" as CFString
        CFPreferencesAppSynchronize(domain)
        if let path = CFPreferencesCopyAppValue("location" as CFString, domain) as? String, !path.isEmpty {
            return URL(fileURLWithPath: (path as NSString).expandingTildeInPath, isDirectory: true).standardizedFileURL
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop", isDirectory: true)
    }

    /// macOS marks the screenshots and recordings it saves, whatever language their names are in.
    nonisolated static func isScreenCapture(_ file: URL) -> Bool {
        ["kMDItemScreenCaptureType", "kMDItemIsScreenCapture", "kMDItemIsScreenRecording"].contains {
            getxattr(file.path, "com.apple.metadata:" + $0, nil, 0, 0, 0) >= 0
        }
    }

    nonisolated static func names(in folder: URL) -> Set<String>? {
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return nil }
        return Set(names.filter { !$0.hasPrefix(".") })
    }
}
```

### `Sources/ClipboardShelf/ClipStore.swift`

```swift
import AppKit
import AVFoundation
import CryptoKit
import UniformTypeIdentifiers

// Clipboard history: the text, pictures and videos you copy are saved here. Text is kept as plain text
// (no fonts, colors or other styling, like "Clear All Formatting"), and nothing else is kept.

/// One format of one clipboard item, e.g. plain text, RTF, PNG or a file link.
typealias Format = (type: String, data: Data)

/// The clipboard format names this app cares about.
enum PasteType {
    static let plainText = "public.utf8-plain-text"
    static let utf16Text = "public.utf16-plain-text"
    static let rtf = "public.rtf"
    static let rtfd = "com.apple.flat-rtfd"
    static let html = "public.html"
    static let webArchive = "com.apple.webarchive"
    static let png = "public.png"
    static let tiff = "public.tiff"
    static let jpeg = "public.jpeg"
    static let heic = "public.heic"
    static let gif = "com.compuserve.gif"
    static let webp = "org.webmproject.webp"
    static let pdf = "com.adobe.pdf"
    static let fileURL = "public.file-url"
    static let url = "public.url"
    static let urlName = "public.url-name"
    static let color = "com.apple.cocoa.pasteboard.color"
    static let source = "org.nspasteboard.source"      // which app put it on the clipboard

    static let images = [png, jpeg, heic, gif, webp, tiff, pdf]
    static let rich = [rtfd, rtf, html, webArchive]
}

/// What kind of thing was copied. It decides how the item looks in the popup.
enum ClipKind: String, Codable, Sendable {
    case text, richText, link, image, file, color, other

    var label: String {
        switch self {
        case .text: "Text"
        case .richText: "Text"             // saved by older versions; it's put back as plain text
        case .link: "Link"
        case .image: "Image"
        case .file: "File"
        case .color: "Color"
        case .other: "Other"
        }
    }
}

/// One thing you copied. The copied data itself is kept in files next to the history list.
struct ClipEntry: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var date: Date
    var kind: ClipKind
    var title: String          // plain-text summary
    var detail: String         // e.g. "1,204 characters", "PNG · 1.2 MB", "3 files"
    var appName: String?       // the app it was copied from
    var appBundleID: String?
    var hash: String           // same content → same hash, so copying it again doesn't add a duplicate
    var pinned: Bool
    var types: [[String]]      // the saved formats, for each clipboard item
    var byteSize: Int
    var customName: String? = nil   // a name you gave it (items that aren't a file on your Mac)
}

enum RenameError: LocalizedError {
    case badCharacters, alreadyExists(String), couldNotRename(String)

    var errorDescription: String? {
        switch self {
        case .badCharacters: "A name can't contain / or :"
        case .alreadyExists(let name): "There's already a file named \(name)"
        case .couldNotRename(let reason): "Couldn't rename the file: \(reason)"
        }
    }
}

/// The content shown for an item, loaded from disk when needed.
enum ClipContent {
    case text(String)
    case image(NSImage)
    case files([URL])
    case color(NSColor)
    case link(URL)
    case formats([String])
}

@MainActor
final class ClipStore: ObservableObject {
    @Published private(set) var entries: [ClipEntry] = []
    @Published var paused = UserDefaults.standard.bool(forKey: "pauseHistory") {
        didSet { UserDefaults.standard.set(paused, forKey: "pauseHistory") }
    }

    nonisolated static let defaultFolder = FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("Clipboard Shelf", isDirectory: true)

    let folder: URL
    private var lastChange = -1
    private var timer: Timer?
    private var thumbnails: [UUID: NSImage] = [:]
    private var noThumbnail: Set<UUID> = []
    private var fileCache: [UUID: [URL]] = [:]
    private var colorCache: [UUID: NSColor] = [:]
    private var fileIcons: [UUID: NSImage] = [:]
    private var appIcons: [String: NSImage] = [:]

    init(folder: URL = ClipStore.defaultFolder) {
        self.folder = folder
        load()
    }

    var maxEntries: Int {
        let value = UserDefaults.standard.integer(forKey: "historySize")
        return value > 0 ? value : 50
    }

    // MARK: Watching the clipboard

    func start() {
        poll()
        let timer = Timer(timeInterval: 0.4, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.poll() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func poll() {
        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastChange else { return }
        lastChange = pasteboard.changeCount
        guard !paused else { return }
        let app = NSWorkspace.shared.frontmostApplication
        capture(from: pasteboard, appName: app?.localizedName, appBundleID: app?.bundleIdentifier)
    }

    /// Things password managers and similar apps mark as private or temporary. These are never saved.
    static let privateMarkers: Set<String> = [
        "org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType", "org.nspasteboard.AutoGeneratedType",
        "com.agilebits.onepassword", "de.petermaurer.TransientPasteboardType", "com.typeit4me.clipping",
        "Pasteboard generator type", "net.antelle.keeweb",
    ]
    static let maxFormatBytes = 64 << 20
    static let maxEntryBytes = 128 << 20

    nonisolated static var ownBundleID: String { Bundle.main.bundleIdentifier ?? "local.clipboardshelf" }

    /// True when the clipboard holds something this app just put back from the history.
    static func isOwnRestore(_ pasteboard: NSPasteboard) -> Bool {
        pasteboard.string(forType: NSPasteboard.PasteboardType(PasteType.source)) == ownBundleID
    }

    @discardableResult
    func capture(from pasteboard: NSPasteboard, appName: String?, appBundleID: String?) -> ClipEntry? {
        guard let pasteboardItems = pasteboard.pasteboardItems, !pasteboardItems.isEmpty,
              !Self.isOwnRestore(pasteboard) else { return nil }
        let allTypes = Set(pasteboardItems.flatMap { $0.types.map(\.rawValue) })
        guard allTypes.isDisjoint(with: Self.privateMarkers) else { return nil }

        var items: [[Format]] = pasteboardItems.map { item in
            var formats: [Format] = []
            for type in item.types {
                guard let data = item.data(forType: type), data.count <= Self.maxFormatBytes else { continue }
                formats.append((type: type.rawValue, data: data))
            }
            return Self.compactImages(formats)
        }.filter { !$0.isEmpty }
        // Only plain text, pictures, and picture or video files are kept
        items = Self.clean(items, onlyMediaFiles: true)
        return add(items, appName: appName, appBundleID: appBundleID)
    }

    /// Adds a screenshot or screen recording that macOS just saved as a file (⌘⇧3, ⌘⇧4, ⌘⇧5),
    /// as if it had been copied. A screenshot is kept as its picture, like one copied with ⌃⌘⇧4;
    /// a recording is kept as its file, with a frame of it as the preview.
    @discardableResult
    func addScreenCapture(_ file: URL) -> ClipEntry? {
        guard !paused, let type = UTType(filenameExtension: file.pathExtension) else { return nil }
        if type.conforms(to: .image) {
            guard let data = try? Data(contentsOf: file), data.count <= Self.maxFormatBytes else { return nil }
            return add(Self.clean([[(type: type.identifier, data: data)]], onlyMediaFiles: true),
                       appName: "Screenshot", appBundleID: Self.screenshotApp)
        }
        guard type.conforms(to: .movie) || type.conforms(to: .video),
              let entry = add([[(type: PasteType.fileURL, data: Data(file.absoluteString.utf8))]],
                              appName: "Screenshot", appBundleID: Self.screenshotApp) else { return nil }
        Task { await addVideoPreview(to: entry.id, from: file) }
        return entry
    }

    static let screenshotApp = "com.apple.screenshot.launcher"

    /// Saves the first frame of a video as the card's preview, and its length next to where it is.
    private func addVideoPreview(to id: UUID, from file: URL) async {
        let asset = AVURLAsset(url: file)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 360, height: 360)
        let duration = try? await asset.load(.duration)
        guard let frame = try? await generator.image(at: .zero).image,
              let png = NSBitmapImageRep(cgImage: frame).representation(using: .png, properties: [:]),
              let index = entries.firstIndex(where: { $0.id == id }) else { return }
        try? png.write(to: directory(for: entries[index]).appendingPathComponent("thumb.png"))
        thumbnails[id] = NSImage(data: png)
        noThumbnail.remove(id)
        if let seconds = duration?.seconds, seconds.isFinite {
            entries[index].detail = Self.clock(seconds) + " · " + entries[index].detail
        }
        saveIndex()
    }

    static func clock(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        return total >= 3600
            ? String(format: "%d:%02d:%02d", total / 3600, total / 60 % 60, total % 60)
            : String(format: "%d:%02d", total / 60, total % 60)
    }

    /// Puts cleaned clipboard items in the history, or moves them to the top if they're already there.
    @discardableResult
    func add(_ items: [[Format]], appName: String?, appBundleID: String?) -> ClipEntry? {
        guard !items.isEmpty, Self.total(items) <= Self.maxEntryBytes else { return nil }

        // Copied the same thing again: move it to the top instead of adding it twice
        let hash = Self.hash(items)
        if let index = entries.firstIndex(where: { $0.hash == hash }) {
            var entry = entries.remove(at: index)
            entry.date = Date()
            if appName != nil { entry.appName = appName; entry.appBundleID = appBundleID }
            entries.insert(entry, at: 0)
            saveIndex()
            return entry
        }

        let summary = Self.summarize(items)
        let entry = ClipEntry(
            id: UUID(), date: Date(), kind: summary.kind, title: summary.title, detail: summary.detail,
            appName: appName, appBundleID: appBundleID, hash: hash, pinned: false,
            types: items.map { $0.map(\.type) }, byteSize: Self.total(items))
        let dir = directory(for: entry)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            for (i, formats) in items.enumerated() {
                for (j, format) in formats.enumerated() {
                    try format.data.write(to: dir.appendingPathComponent("\(i)-\(j).bin"))
                }
            }
        } catch {
            try? FileManager.default.removeItem(at: dir)
            return nil
        }
        if summary.kind == .image, let image = Self.firstImage(items), let thumb = Self.thumbnailPNG(from: image.data) {
            try? thumb.write(to: dir.appendingPathComponent("thumb.png"))
        }
        entries.insert(entry, at: 0)
        trim()
        saveIndex()
        return entry
    }

    // MARK: Putting things back

    /// Puts an item back on the clipboard, in all its original formats, and moves it to the top.
    func copy(_ entry: ClipEntry, to pasteboard: NSPasteboard = .general) {
        let objects = pasteboardItems(for: entry, marked: true)
        guard !objects.isEmpty else { return }
        pasteboard.clearContents()
        pasteboard.writeObjects(objects)
        moveToTop(entry.id)
    }

    /// The item in all its formats, for dragging into another app (dragging needs no permission).
    /// A picture that isn't a file on your Mac also comes as a PNG file, because many apps
    /// (chats, browsers) only take dropped files.
    func dragItems(for entry: ClipEntry) -> [NSPasteboardItem] {
        let items = pasteboardItems(for: entry, marked: false)
        guard entry.kind == .image, let first = items.first, !first.types.contains(.fileURL),
              let png = first.data(forType: .png)
                ?? first.data(forType: .tiff).flatMap({ NSBitmapImageRep(data: $0)?.representation(using: .png, properties: [:]) })
        else { return items }
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("Clipboard Shelf drags", isDirectory: true)
            .appendingPathComponent(entry.id.uuidString, isDirectory: true)
        let file = folder.appendingPathComponent((entry.customName ?? "Clipboard image") + ".png")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try png.write(to: file)
            first.setString(file.absoluteString, forType: .fileURL)
        } catch {
            Log.write("couldn't make a file to drag the picture: \(error.localizedDescription)")
        }
        return items
    }

    /// The saved formats as pasteboard items: plain text, a picture, or files, never styling.
    /// `marked` adds the note that tells this app not to save it again.
    private func pasteboardItems(for entry: ClipEntry, marked: Bool) -> [NSPasteboardItem] {
        let saved = formats(for: entry).filter { !$0.isEmpty }
        // Items saved by older versions can still have styling; leave it out. (Old colors and app data,
        // which have no text or picture, go back as they were.)
        let cleaned = Self.clean(saved, onlyMediaFiles: false)
        let items = cleaned.isEmpty ? saved : cleaned
        return items.enumerated().map { index, formats -> NSPasteboardItem in
            let item = NSPasteboardItem()
            for format in formats where format.type != PasteType.source {
                item.setData(format.data, forType: NSPasteboard.PasteboardType(format.type))
            }
            // Pictures were saved as PNG; older apps also want TIFF
            if let png = formats.first(where: { $0.type == PasteType.png })?.data,
               !formats.contains(where: { $0.type == PasteType.tiff }),
               let tiff = NSBitmapImageRep(data: png)?.tiffRepresentation {
                item.setData(tiff, forType: .tiff)
            }
            if marked, index == 0 { item.setString(Self.ownBundleID, forType: NSPasteboard.PasteboardType(PasteType.source)) }
            return item
        }
    }

    func moveToTop(_ id: UUID) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        var entry = entries.remove(at: index)
        entry.date = Date()
        entries.insert(entry, at: 0)
        saveIndex()
    }

    // MARK: Rename

    /// The file on your Mac this item is, if it's exactly one file that still exists.
    func localFile(for entry: ClipEntry) -> URL? {
        guard entry.kind == .file else { return nil }
        let urls = fileURLs(for: entry)
        guard urls.count == 1, FileManager.default.fileExists(atPath: urls[0].path) else { return nil }
        return urls[0]
    }

    /// Renames an item. If it's a file on your Mac, the file itself is renamed too (keeping its extension),
    /// and the saved copy is updated so pasting it still finds the file. Otherwise the name is kept in the history.
    /// An empty name removes a name you gave it.
    func rename(_ entry: ClipEntry, to newName: String) throws {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.contains("/"), !name.contains(":") else { throw RenameError.badCharacters }

        guard let old = localFile(for: entry) else {
            entries[index].customName = name.isEmpty ? nil : name
            saveIndex()
            return
        }
        // Renaming never changes what kind of file it is: the extension stays, even if it was typed in too
        var base = name
        if !old.pathExtension.isEmpty, base.lowercased().hasSuffix("." + old.pathExtension.lowercased()) {
            base = String(base.dropLast(old.pathExtension.count + 1))
        }
        guard !base.isEmpty else { return }
        let fileName = old.pathExtension.isEmpty ? base : base + "." + old.pathExtension
        let new = old.deletingLastPathComponent().appendingPathComponent(fileName)
        guard new.path != old.path else { return }
        // A change of capital letters only is the same file on most Macs, so that's allowed
        let onlyCaseChanges = new.path.lowercased() == old.path.lowercased()
        guard onlyCaseChanges || !FileManager.default.fileExists(atPath: new.path) else {
            throw RenameError.alreadyExists(fileName)
        }
        guard Darwin.rename(old.path, new.path) == 0 else {
            throw RenameError.couldNotRename(String(cString: strerror(errno)))
        }

        // Point the saved copy at the new name
        var items = formats(for: entry)
        for i in items.indices {
            for j in items[i].indices {
                let format = items[i][j]
                var data: Data?
                switch format.type {
                case PasteType.fileURL:
                    data = Data(new.absoluteString.utf8)
                case PasteType.plainText where String(data: format.data, encoding: .utf8) == old.lastPathComponent:
                    data = Data(fileName.utf8)
                case "NSFilenamesPboardType":
                    data = try? PropertyListSerialization.data(fromPropertyList: [new.path], format: .xml, options: 0)
                default:
                    break
                }
                if let data {
                    items[i][j] = (type: format.type, data: data)
                    try? data.write(to: directory(for: entry).appendingPathComponent("\(i)-\(j).bin"))
                }
            }
        }
        fileCache[entry.id] = [new]
        entries[index].title = fileName
        entries[index].customName = nil
        entries[index].hash = Self.hash(items)
        entries[index].byteSize = Self.total(items)
        saveIndex()
        Log.write("renamed a file in the history to \(fileName)")
    }

    // MARK: Pin, delete, clear

    func togglePin(_ entry: ClipEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[index].pinned.toggle()
        trim()
        saveIndex()
    }

    func delete(_ entry: ClipEntry) {
        entries.removeAll { $0.id == entry.id }
        removeFiles(of: entry)
        saveIndex()
    }

    /// Deletes everything except pinned items.
    func clearHistory() {
        let removed = entries.filter { !$0.pinned }
        entries.removeAll { !$0.pinned }
        for entry in removed { removeFiles(of: entry) }
        saveIndex()
    }

    func applyHistorySize() {
        trim()
        saveIndex()
    }

    /// Keeps the newest unpinned items up to the history size. Pinned items always stay.
    private func trim() {
        let limit = maxEntries
        var unpinned = 0
        var removed: [ClipEntry] = []
        entries.removeAll { entry in
            guard !entry.pinned else { return false }
            unpinned += 1
            guard unpinned > limit else { return false }
            removed.append(entry)
            return true
        }
        for entry in removed { removeFiles(of: entry) }
    }

    // MARK: Reading saved items

    func formats(for entry: ClipEntry) -> [[Format]] {
        let dir = directory(for: entry)
        return entry.types.enumerated().map { i, types in
            types.enumerated().compactMap { j, type in
                (try? Data(contentsOf: dir.appendingPathComponent("\(i)-\(j).bin"))).map { (type: type, data: $0) }
            }
        }
    }

    func content(for entry: ClipEntry) -> ClipContent {
        let items = formats(for: entry)
        switch entry.kind {
        case .text, .richText:
            if let text = Self.plainText(items) ?? Self.attributedText(items)?.string { return .text(text) }
        case .link:
            if let url = Self.plainText(items).flatMap(Self.webURL) ?? Self.linkURL(items) { return .link(url) }
        case .image:
            if let image = Self.firstImage(items).flatMap({ NSImage(data: $0.data) }) { return .image(image) }
        case .file:
            return .files(fileURLs(for: entry))
        case .color:
            if let color = color(for: entry) { return .color(color) }
        case .other:
            break
        }
        return .formats(formatNames(for: entry))
    }

    func thumbnail(for entry: ClipEntry) -> NSImage? {
        if let cached = thumbnails[entry.id] { return cached }
        guard !noThumbnail.contains(entry.id) else { return nil }
        guard let image = NSImage(contentsOf: directory(for: entry).appendingPathComponent("thumb.png")) else {
            noThumbnail.insert(entry.id)
            return nil
        }
        thumbnails[entry.id] = image
        return image
    }

    /// True for a video file, which the popup labels "Video" instead of "File".
    func isVideo(_ entry: ClipEntry) -> Bool {
        guard entry.kind == .file, let url = fileURLs(for: entry).first, fileURLs(for: entry).count == 1,
              let type = UTType(filenameExtension: url.pathExtension) else { return false }
        return type.conforms(to: .movie) || type.conforms(to: .video)
    }

    func fileURLs(for entry: ClipEntry) -> [URL] {
        if let cached = fileCache[entry.id] { return cached }
        let urls = Self.fileURLs(in: formats(for: entry))
        fileCache[entry.id] = urls
        return urls
    }

    func fileIcon(for entry: ClipEntry) -> NSImage {
        if let cached = fileIcons[entry.id] { return cached }
        let icon = fileURLs(for: entry).first.map { NSWorkspace.shared.icon(forFile: $0.path) }
            ?? NSWorkspace.shared.icon(for: .data)
        fileIcons[entry.id] = icon
        return icon
    }

    func color(for entry: ClipEntry) -> NSColor? {
        if let cached = colorCache[entry.id] { return cached }
        guard let data = Self.first(PasteType.color, in: formats(for: entry)), let color = Self.decodeColor(data) else { return nil }
        colorCache[entry.id] = color
        return color
    }

    func appIcon(_ bundleID: String?) -> NSImage? {
        guard let bundleID else { return nil }
        if let cached = appIcons[bundleID] { return cached }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return nil }
        let icon = NSWorkspace.shared.icon(forFile: url.path)
        appIcons[bundleID] = icon
        return icon
    }

    func formatNames(for entry: ClipEntry) -> [String] {
        Self.formatNames(entry.types.flatMap { $0 })
    }

    // MARK: Saving

    private var itemsFolder: URL { folder.appendingPathComponent("items", isDirectory: true) }
    private var indexFile: URL { folder.appendingPathComponent("history.json") }

    private func directory(for entry: ClipEntry) -> URL {
        itemsFolder.appendingPathComponent(entry.id.uuidString, isDirectory: true)
    }

    private func removeFiles(of entry: ClipEntry) {
        try? FileManager.default.removeItem(at: directory(for: entry))
        thumbnails[entry.id] = nil
        noThumbnail.remove(entry.id)
        fileCache[entry.id] = nil
        colorCache[entry.id] = nil
        fileIcons[entry.id] = nil
    }

    private func load() {
        if let data = try? Data(contentsOf: indexFile),
           let saved = try? JSONDecoder().decode([ClipEntry].self, from: data) {
            entries = saved.filter { FileManager.default.fileExists(atPath: directory(for: $0).path) }
        }
        // Remove saved data that no history item points to any more
        let known = Set(entries.map(\.id.uuidString))
        let folders = (try? FileManager.default.contentsOfDirectory(at: itemsFolder, includingPropertiesForKeys: nil)) ?? []
        for dir in folders where !known.contains(dir.lastPathComponent) {
            try? FileManager.default.removeItem(at: dir)
        }
    }

    private func saveIndex() {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(entries) {
            try? data.write(to: indexFile, options: .atomic)
        }
    }

    // MARK: Understanding what was copied

    struct Summary {
        var kind: ClipKind
        var title: String
        var detail: String
    }

    static func summarize(_ items: [[Format]]) -> Summary {
        let files = fileURLs(in: items)
        if !files.isEmpty {
            let names = files.map(\.lastPathComponent)
            let title = names.count <= 3
                ? names.joined(separator: ", ")
                : names.prefix(3).joined(separator: ", ") + " and \(names.count - 3) more"
            let detail = files.count == 1 ? abbreviate(files[0].deletingLastPathComponent().path) : "\(files.count) files"
            return Summary(kind: .file, title: title, detail: detail)
        }
        if let data = first(PasteType.color, in: items), let color = decodeColor(data) {
            return Summary(kind: .color, title: hex(color), detail: rgb(color))
        }
        if let text = plainText(items), !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            if let url = webURL(text) {
                return Summary(kind: .link, title: url.absoluteString, detail: url.host() ?? "Link")
            }
            let rich = PasteType.rich.contains { first($0, in: items) != nil }
            return Summary(kind: rich ? .richText : .text, title: oneLine(text), detail: textStats(text))
        }
        if let image = firstImage(items) {
            let size = imageSize(image.data).map { "\($0.width) × \($0.height)" }
            let bytes = ByteCountFormatter.string(fromByteCount: Int64(image.data.count), countStyle: .file)
            return Summary(kind: .image, title: size.map { "Image, \($0)" } ?? "Image",
                           detail: "\(formatName(image.type)) · \(bytes)")
        }
        if let url = linkURL(items) {
            return Summary(kind: .link, title: url.absoluteString, detail: url.host() ?? "Link")
        }
        if let text = attributedText(items)?.string.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
            return Summary(kind: .richText, title: oneLine(text), detail: textStats(text))
        }
        let names = formatNames(items.flatMap { $0.map(\.type) })
        return Summary(kind: .other, title: names.prefix(3).joined(separator: ", "),
                       detail: "\(names.count) format\(names.count == 1 ? "" : "s")")
    }

    /// What's kept of a copy: files (with `onlyMediaFiles`, only pictures and videos), otherwise its text
    /// as plain text, otherwise its picture. No fonts, colors, links or other styling, and none of the
    /// other formats apps add. Empty when there's nothing of those.
    static func clean(_ items: [[Format]], onlyMediaFiles: Bool) -> [[Format]] {
        // Files from Finder: just the link to each file (not its icon or name as text)
        let files = items.compactMap { formats in formats.first { $0.type == PasteType.fileURL }.map { [$0] } }
        if !files.isEmpty {
            return onlyMediaFiles ? files.filter { fileURLs(in: [$0]).first.map(isPictureOrVideo) ?? false } : files
        }
        // Text, also when it was copied with styling: plain text only. ("Copy Image" in a browser also
        // gives the picture's web address as text; then it's the picture that's wanted.)
        let image = firstImage(items)
        // (Text read out of RTF or HTML ends with a line break the copy didn't have; that's left off.)
        if let text = (plainText(items) ?? attributedText(items)?.string.trimmingCharacters(in: .newlines))?
            .replacingOccurrences(of: "\u{FFFC}", with: ""),
           !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, image == nil || webURL(text) == nil {
            return [[(type: PasteType.plainText, data: Data(text.utf8))]]
        }
        // A picture: PNG, or its own format (JPEG, GIF...) plus a PNG for apps that want one
        if let image {
            if image.type == PasteType.png { return [[image]] }
            let png = pngData(from: image.data)
            if [PasteType.tiff, PasteType.pdf].contains(image.type) { return png.map { [[(type: PasteType.png, data: $0)]] } ?? [] }
            return [[image] + (png.map { [(type: PasteType.png, data: $0)] } ?? [])]
        }
        return []
    }

    static func isPictureOrVideo(_ url: URL) -> Bool {
        guard let type = UTType(filenameExtension: url.pathExtension) else { return false }
        return type.conforms(to: .image) || type.conforms(to: .movie) || type.conforms(to: .video)
    }

    static func pngData(from data: Data) -> Data? {
        if let rep = NSBitmapImageRep(data: data), let png = rep.representation(using: .png, properties: [:]) { return png }
        guard let tiff = NSImage(data: data)?.tiffRepresentation else { return nil }
        return NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])
    }

    static func first(_ type: String, in items: [[Format]]) -> Data? {
        for formats in items {
            if let format = formats.first(where: { $0.type == type }) { return format.data }
        }
        return nil
    }

    static func plainText(_ items: [[Format]]) -> String? {
        if let data = first(PasteType.plainText, in: items) { return String(data: data, encoding: .utf8) }
        if let data = first(PasteType.utf16Text, in: items) { return String(data: data, encoding: .utf16) }
        return nil
    }

    static func attributedText(_ items: [[Format]]) -> NSAttributedString? {
        if let data = first(PasteType.rtfd, in: items), let text = NSAttributedString(rtfd: data, documentAttributes: nil) {
            return text
        }
        if let data = first(PasteType.rtf, in: items), let text = NSAttributedString(rtf: data, documentAttributes: nil) {
            return text
        }
        if let data = first(PasteType.html, in: items), var html = String(data: data, encoding: .utf8) {
            // Don't let reading it load pictures, styles or scripts from the internet
            for pattern in ["<img[^>]*>", "<script[\\s\\S]*?</script>", "<link[^>]*>", "<iframe[\\s\\S]*?</iframe>", "url\\([^)]*\\)"] {
                html = html.replacingOccurrences(of: pattern, with: "", options: [.regularExpression, .caseInsensitive])
            }
            return try? NSAttributedString(
                data: Data(html.utf8),
                options: [.documentType: NSAttributedString.DocumentType.html,
                          .characterEncoding: String.Encoding.utf8.rawValue],
                documentAttributes: nil)
        }
        return nil
    }

    static func firstImage(_ items: [[Format]]) -> Format? {
        for type in PasteType.images {
            if let data = first(type, in: items) { return (type: type, data: data) }
        }
        return nil
    }

    static func imageSize(_ data: Data) -> (width: Int, height: Int)? {
        if let rep = NSBitmapImageRep(data: data) { return (rep.pixelsWide, rep.pixelsHigh) }
        if let image = NSImage(data: data) { return (Int(image.size.width), Int(image.size.height)) }
        return nil
    }

    static func fileURLs(in items: [[Format]]) -> [URL] {
        items.compactMap { formats in
            guard let data = formats.first(where: { $0.type == PasteType.fileURL })?.data,
                  let text = String(data: data, encoding: .utf8)?
                    .trimmingCharacters(in: .whitespacesAndNewlines.union(.controlCharacters)),
                  let url = URL(string: text) else { return nil }
            // Finder copies "file reference" links; turn them into normal paths
            return (url as NSURL).filePathURL ?? url
        }
    }

    static func linkURL(_ items: [[Format]]) -> URL? {
        guard let data = first(PasteType.url, in: items),
              let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
              let url = URL(string: text), url.scheme != nil, !url.isFileURL else { return nil }
        return url
    }

    static func webURL(_ text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.rangeOfCharacter(from: .whitespacesAndNewlines) == nil,
              let url = URL(string: trimmed), let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme), url.host() != nil else { return nil }
        return url
    }

    static func decodeColor(_ data: Data) -> NSColor? {
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("ClipboardShelf.color"))
        pasteboard.clearContents()
        pasteboard.setData(data, forType: .color)
        return NSColor(from: pasteboard)
    }

    static func hex(_ color: NSColor) -> String {
        guard let c = color.usingColorSpace(.sRGB) else { return "Color" }
        return String(format: "#%02X%02X%02X", byte(c.redComponent), byte(c.greenComponent), byte(c.blueComponent))
    }

    static func rgb(_ color: NSColor) -> String {
        guard let c = color.usingColorSpace(.sRGB) else { return "" }
        var text = "RGB \(byte(c.redComponent)), \(byte(c.greenComponent)), \(byte(c.blueComponent))"
        if c.alphaComponent < 1 { text += ", \(Int((c.alphaComponent * 100).rounded()))% opacity" }
        return text
    }

    private static func byte(_ value: CGFloat) -> Int { Int((min(max(value, 0), 1) * 255).rounded()) }

    static func oneLine(_ text: String) -> String {
        let words = text.prefix(20_000).split(whereSeparator: { $0.isWhitespace || $0.isNewline })
        return String(words.joined(separator: " ").prefix(2_000))
    }

    static func textStats(_ text: String) -> String {
        let english = Locale(identifier: "en_US")
        let count = text.count
        let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).count
        let characters = "\(count.formatted(.number.locale(english))) character\(count == 1 ? "" : "s")"
        return lines > 1 ? characters + ", \(lines.formatted(.number.locale(english))) lines" : characters
    }

    static func abbreviate(_ path: String) -> String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return path.hasPrefix(home) ? "~" + path.dropFirst(home.count) : path
    }

    static func formatName(_ type: String) -> String {
        switch type {
        case PasteType.plainText, PasteType.utf16Text, "NSStringPboardType", "public.utf16-external-plain-text":
            return "Plain text"
        case PasteType.rtf, "NeXT Rich Text Format v1.0 pasteboard type": return "RTF"
        case PasteType.rtfd, "com.apple.rtfd", "NeXT RTFD pasteboard type": return "RTFD"
        case PasteType.html, "Apple HTML pasteboard type": return "HTML"
        case PasteType.webArchive, "Apple Web Archive pasteboard type": return "Web archive"
        case PasteType.png, "Apple PNG pasteboard type": return "PNG"
        case PasteType.tiff, "NeXT TIFF v4.0 pasteboard type": return "TIFF"
        case PasteType.jpeg: return "JPEG"
        case PasteType.heic: return "HEIC"
        case PasteType.gif: return "GIF"
        case PasteType.webp: return "WebP"
        case PasteType.pdf, "Apple PDF pasteboard type": return "PDF"
        case PasteType.fileURL, "NSFilenamesPboardType": return "File"
        case PasteType.url, "Apple URL pasteboard type": return "URL"
        case PasteType.urlName: return "URL title"
        case PasteType.color: return "Color"
        default:
            if type.hasPrefix("dyn.") { return "App data" }
            return UTType(type)?.localizedDescription ?? type
        }
    }

    static func formatNames(_ types: [String]) -> [String] {
        var seen = Set<String>()
        return types.filter { $0 != PasteType.source }.map(formatName).filter { seen.insert($0).inserted }
    }

    /// A copied picture often comes as a huge uncompressed TIFF. Keep it as PNG instead.
    static func compactImages(_ formats: [Format]) -> [Format] {
        guard let tiffIndex = formats.firstIndex(where: { $0.type == PasteType.tiff }) else { return formats }
        var result = formats
        if !result.contains(where: { $0.type == PasteType.png }) {
            guard let png = NSBitmapImageRep(data: result[tiffIndex].data)?.representation(using: .png, properties: [:])
            else { return formats }
            result.append((type: PasteType.png, data: png))
        }
        result.remove(at: tiffIndex)
        return result
    }

    static func total(_ items: [[Format]]) -> Int {
        items.reduce(0) { sum, formats in formats.reduce(sum) { $0 + $1.data.count } }
    }

    static func hash(_ items: [[Format]]) -> String {
        var hasher = SHA256()
        for formats in items {
            for format in formats.sorted(by: { $0.type < $1.type }) where format.type != PasteType.source {
                hasher.update(data: Data(format.type.utf8))
                hasher.update(data: format.data)
            }
            hasher.update(data: Data([0]))
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    static func thumbnailPNG(from data: Data, maxSide: CGFloat = 360) -> Data? {
        guard let image = NSImage(data: data), image.size.width > 0, image.size.height > 0 else { return nil }
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let width = max(1, Int((image.size.width * scale).rounded()))
        let height = max(1, Int((image.size.height * scale).rounded()))
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        image.draw(in: NSRect(x: 0, y: 0, width: width, height: height))
        NSGraphicsContext.restoreGraphicsState()
        return rep.representation(using: .png, properties: [:])
    }
}
```

### `Sources/ClipboardShelf/ClipboardPopup.swift`

```swift
import AppKit
import Carbon.HIToolbox
import SwiftUI

// The clipboard popup: a small window like Windows' clipboard history (Win + V), opened with ⌃V.
// It's drawn in the "neumorphic" soft style: everything is the same light gray, cards rise gently out of it
// (a white glow on the top left, a soft gray-blue shadow on the bottom right), and the selected card is pressed in.

final class PopupPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// The popup's SwiftUI view. While the list scrolls under a still mouse, AppKit sets the mouse pointer
/// again on every frame. Each time, macOS redraws the pointer, which is slow when its size or color is
/// changed in Accessibility settings, and it made scrolling stutter. A few times a second is plenty.
final class PopupHostingView: NSHostingView<ClipboardBoard> {
    private var lastPointerUpdate: TimeInterval = 0

    override func cursorUpdate(with event: NSEvent) {
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastPointerUpdate > 0.25 else { return }
        lastPointerUpdate = now
        super.cursorUpdate(with: event)
    }
}

@MainActor
final class PopupModel: ObservableObject {
    @Published var selectedID: UUID?
    @Published var openCount = 0
    @Published var canPaste = AXIsProcessTrusted()      // macOS lets this app press ⌘V for you
    @Published var renamingID: UUID?                     // the card whose name is being edited
    @Published var renameMessage: String?                // why the last rename didn't work

    func selection(in entries: [ClipEntry]) -> ClipEntry? {
        entries.first { $0.id == selectedID } ?? entries.first
    }

    func move(by step: Int, in entries: [ClipEntry]) {
        guard !entries.isEmpty else { return }
        let current = entries.firstIndex { $0.id == selectedID } ?? 0
        selectedID = entries[min(max(current + step, 0), entries.count - 1)].id
    }
}

@MainActor
final class ClipboardPopup: NSObject, NSWindowDelegate {
    /// The window is a little bigger than the card, so the card's shadow fits around it.
    static let size = NSSize(width: 448, height: 640)
    static let margin: CGFloat = 24

    let store: ClipStore
    let hotKeys: HotKeyCenter
    let model = PopupModel()
    var onOpenSettings: @MainActor () -> Void = {}
    private let panel: PopupPanel
    private let hosting: PopupHostingView
    private var keyMonitor: Any?
    private var permissionTimer: Timer?
    private var lastHidden = Date.distantPast
    private weak var cachedScrollView: NSScrollView?

    init(store: ClipStore, hotKeys: HotKeyCenter) {
        self.store = store
        self.hotKeys = hotKeys
        panel = PopupPanel(contentRect: NSRect(origin: .zero, size: Self.size),
                           styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        hosting = PopupHostingView(rootView: ClipboardBoard(store: store, model: model, onChoose: { _, _ in }, onSettings: {}))
        super.init()
        hosting.rootView = ClipboardBoard(
            store: store, model: model,
            onChoose: { [weak self] entry, alternate in self?.choose(entry, alternate: alternate) },
            onSettings: { [weak self] in self?.openSettings() },
            onDrag: { [weak self] entry in self?.beginDrag(entry) })
        panel.level = .popUpMenu
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false                  // the card draws its own shadow
        panel.acceptsMouseMovedEvents = true
        panel.delegate = self
        panel.appearance = NSAppearance(named: .aqua)
        hosting.frame = NSRect(origin: .zero, size: Self.size)
        hosting.sizingOptions = []
        panel.contentView = hosting
    }

    var isVisible: Bool { panel.isVisible }

    /// Closed a moment ago (clicking the menu bar icon closes it before the click arrives).
    var justClosed: Bool { Date().timeIntervalSince(lastHidden) < 0.35 }

    func toggle() {
        if isVisible { hide() } else { show() }
    }

    /// Opens next to the text cursor, or under `anchor` (the menu bar icon) when given.
    func show(below anchor: NSRect? = nil) {
        model.selectedID = nil
        model.openCount += 1
        model.canPaste = AXIsProcessTrusted()
        panel.setFrameOrigin(anchor.map(origin(below:)) ?? origin())
        panel.makeKeyAndOrderFront(nil)
        if keyMonitor == nil {
            keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self, event.window === self.panel else { return event }
                return self.handleKey(event) ? nil : event
            }
        }
        // Notice when Accessibility gets turned on while it's open, so the notice goes away by itself
        permissionTimer?.invalidate()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let trusted = AXIsProcessTrusted()
                if self.model.canPaste != trusted { self.model.canPaste = trusted }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        permissionTimer = timer
        // Scrolling anywhere on the screen scrolls the clipboard while it's open
        hotKeys.redirectScrolling(to: cardFrameForEvents()) { event in
            nonisolated(unsafe) let event = event
            MainActor.assumeIsolated { [weak self] in self?.scroll(with: event) }
        }
    }

    func hide() {
        model.renamingID = nil
        model.renameMessage = nil
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        hotKeys.redirectScrolling(to: nil, handler: nil)
        permissionTimer?.invalidate()
        permissionTimer = nil
        if panel.isVisible { lastHidden = Date() }
        panel.orderOut(nil)
    }

    func windowDidResignKey(_ notification: Notification) {
        guard !dragging else { return }    // dragging an item out takes the focus away for a moment
        hide()
    }

    // MARK: Dragging an item into another app
    //
    // Like dropping a file into a chat: it lands where you let go, in any app, and needs no permission.

    private var dragging = false
    private var draggedEntry: ClipEntry?

    func beginDrag(_ entry: ClipEntry) {
        guard !dragging, model.renamingID == nil,
              let event = NSApp.currentEvent, event.type == .leftMouseDragged, event.window === panel else { return }
        let writers = store.dragItems(for: entry)
        guard !writers.isEmpty else { return }
        let image = dragImage(for: entry)
        let point = hosting.convert(event.locationInWindow, from: nil)
        let items = writers.enumerated().map { index, writer -> NSDraggingItem in
            let item = NSDraggingItem(pasteboardWriter: writer)
            let offset = CGFloat(index) * 8
            item.setDraggingFrame(NSRect(x: point.x - image.size.width / 2 + offset, y: point.y - image.size.height / 2 + offset,
                                         width: image.size.width, height: image.size.height), contents: image)
            return item
        }
        dragging = true
        draggedEntry = entry
        let session = hosting.beginDraggingSession(with: items, event: event, source: self)
        session.animatesToStartingPositionsOnCancelOrFail = false
        session.draggingFormation = .pile
    }

    /// A small picture of the card, to drag around.
    private func dragImage(for entry: ClipEntry) -> NSImage {
        let card = ClipTile(store: store, entry: entry, selected: false, pasteAutomatically: false, onChoose: { _, _ in })
            .frame(width: 260)
            .padding(14)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: card)
        renderer.scale = panel.backingScaleFactor
        if let image = renderer.nsImage { return image }
        return NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: nil) ?? NSImage()
    }

    // MARK: Where it opens
    //
    // Always on the screen you're working on (Mac screen or external monitor), and always fully on it:
    // clear of the menu bar, the Dock and the notch, whatever the screen's size.

    enum Placement: String, CaseIterable, Sendable {
        case textCursor, mouse, center
        var label: String {
            switch self {
            case .textCursor: "Next to the text cursor"
            case .mouse: "At the mouse pointer"
            case .center: "In the middle of the screen"
            }
        }
        static var current: Placement {
            Placement(rawValue: UserDefaults.standard.string(forKey: "popupPlacement") ?? "") ?? .textCursor
        }
    }

    private var layout: PopupLayout {
        PopupLayout(screens: NSScreen.screens.map { PopupLayout.Screen(frame: $0.frame, visible: $0.visibleFrame) },
                    size: Self.size, margin: Self.margin)
    }

    private func origin() -> NSPoint {
        layout.origin(mode: Placement.current, caret: Caret.rect(), mouse: NSEvent.mouseLocation, window: FocusedWindow.frame())
    }

    private func origin(below anchor: NSRect) -> NSPoint {
        layout.origin(below: anchor)
    }

    // MARK: Scrolling

    /// The card's area in the coordinates keyboard and mouse events use (top-left origin).
    private func cardFrameForEvents() -> CGRect {
        let card = panel.frame.insetBy(dx: Self.margin, dy: Self.margin)
        let mainHeight = NSScreen.screens.first?.frame.height ?? 0
        return CGRect(x: card.minX, y: mainHeight - card.maxY, width: card.width, height: card.height)
    }

    private func scroll(with cgEvent: CGEvent) {
        guard let event = NSEvent(cgEvent: cgEvent), let scrollView = listScrollView() else { return }
        scrollView.scrollWheel(with: event)
    }

    private func listScrollView() -> NSScrollView? {
        if let cachedScrollView, cachedScrollView.window != nil { return cachedScrollView }
        func find(_ view: NSView) -> NSScrollView? {
            if let scrollView = view as? NSScrollView { return scrollView }
            for subview in view.subviews { if let found = find(subview) { return found } }
            return nil
        }
        cachedScrollView = find(hosting)
        return cachedScrollView
    }

    // MARK: Choosing and keys

    /// Puts the item back on the clipboard and pastes it into the text field you were typing in, in any app.
    func choose(_ entry: ClipEntry, alternate: Bool) {
        let automatic = UserDefaults.standard.bool(forKey: "pasteAutomatically")
        let paste = alternate ? !automatic : automatic
        store.copy(entry)
        hide()
        guard paste else { return Log.write("copied \(entry.kind.rawValue), not pasting (copy only)") }
        let app = NSWorkspace.shared.frontmostApplication?.localizedName ?? "?"
        guard AXIsProcessTrusted() else {
            // Not allowed to press keys for you: the notice at the top of the clipboard says so
            Log.write("copied \(entry.kind.rawValue), can't paste into \(app): no Accessibility permission")
            return
        }
        Log.write("pasting \(entry.kind.rawValue) into \(app)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { Paster.pressCommandV() }
    }

    /// Shows macOS's own "allow Clipboard Shelf to control this computer" prompt and the Accessibility settings.
    /// Only when you ask for it (the Allow buttons), so it never keeps popping up by itself.
    static func askForAccessibility() {
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private func openSettings() {
        hide()
        onOpenSettings()
    }

    /// Returns false for keys that should go on to the window (typing a new name).
    private func handleKey(_ event: NSEvent) -> Bool {
        // While a name is being edited, every key goes to the name field (↩ saves, esc cancels)
        guard model.renamingID == nil else { return false }
        let entries = store.entries
        let command = event.modifierFlags.contains(.command)
        switch Int(event.keyCode) {
        case kVK_DownArrow: model.move(by: 1, in: entries)
        case kVK_UpArrow: model.move(by: -1, in: entries)
        case kVK_PageDown: model.move(by: 5, in: entries)
        case kVK_PageUp: model.move(by: -5, in: entries)
        case kVK_Home: model.selectedID = entries.first?.id
        case kVK_End: model.selectedID = entries.last?.id
        case kVK_Return, kVK_ANSI_KeypadEnter:
            if let entry = model.selection(in: entries) { choose(entry, alternate: command) }
        case kVK_Escape:
            hide()
        case kVK_Delete, kVK_ForwardDelete:
            guard let entry = model.selection(in: entries) else { return true }
            model.selectedID = entry.id
            model.move(by: 1, in: entries)              // select the next one
            if model.selectedID == entry.id { model.move(by: -1, in: entries) }
            store.delete(entry)
        default:
            guard command else { return true }
            switch event.charactersIgnoringModifiers?.lowercased() {
            case "p": if let entry = model.selection(in: entries) { store.togglePin(entry) }
            case "r":
                if let entry = model.selection(in: entries) {
                    model.selectedID = entry.id
                    model.renameMessage = nil
                    model.renamingID = entry.id
                }
            case ",": openSettings()
            case "w": hide()
            default: break
            }
        }
        return true
    }
}

/// Works out where the popup goes from plain rectangles (in AppKit screen coordinates), so it can be
/// checked with made-up screen layouts: a monitor to the left, right or above, of any size.
struct PopupLayout {
    struct Screen {
        let frame: NSRect      // the whole screen
        let visible: NSRect    // without the menu bar and the Dock
    }

    let screens: [Screen]
    let size: NSSize           // the popup window, including its transparent shadow margin
    let margin: CGFloat

    func origin(mode: ClipboardPopup.Placement, caret: NSRect?, mouse: NSPoint, window: NSRect?) -> NSPoint {
        switch mode {
        case .mouse:
            return place(near: NSRect(origin: mouse, size: .zero))
        case .center:
            return centered(in: screen(for: window.map(center) ?? mouse).visible)
        case .textCursor:
            if let caret { return place(near: caret) }
            // Some apps (Chrome, Electron apps) don't say where their text cursor is. Then use the mouse,
            // unless it's on another screen than the window you're typing in: then the middle of that window.
            if let window, screen(for: center(window)).frame != screen(for: mouse).frame {
                return centered(in: window)
            }
            return place(near: NSRect(origin: mouse, size: .zero))
        }
    }

    /// Under the menu bar icon, on the screen whose menu bar was clicked.
    func origin(below anchor: NSRect) -> NSPoint {
        let area = screen(for: center(anchor)).visible
        return clamped(NSPoint(x: anchor.midX - size.width / 2, y: area.maxY - size.height + margin - 6), to: area)
    }

    /// Just below `anchor`, a little to its left; above it when there's no room below.
    func place(near anchor: NSRect) -> NSPoint {
        let area = screen(for: anchor.origin).visible
        let x = anchor.minX - margin - 24
        var y = anchor.minY - size.height + margin - 6
        if y < area.minY - margin { y = anchor.maxY - margin + 6 }
        return clamped(NSPoint(x: x, y: y), to: area)
    }

    func centered(in rect: NSRect) -> NSPoint {
        let point = NSPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2)
        return clamped(point, to: screen(for: center(rect)).visible)
    }

    /// Moves the popup so the card (not its transparent shadow margin) is fully inside `area`.
    func clamped(_ point: NSPoint, to area: NSRect) -> NSPoint {
        NSPoint(x: min(max(point.x, area.minX - margin), area.maxX - size.width + margin),
                y: min(max(point.y, area.minY - margin), area.maxY - size.height + margin))
    }

    /// The screen a point is on, or the nearest one (a point can sit in a gap between screens).
    func screen(for point: NSPoint) -> Screen {
        if let screen = screens.first(where: { $0.frame.contains(point) }) { return screen }
        func distance(_ screen: Screen) -> CGFloat {
            let f = screen.frame
            let dx = max(f.minX - point.x, 0, point.x - f.maxX), dy = max(f.minY - point.y, 0, point.y - f.maxY)
            return dx * dx + dy * dy
        }
        return screens.min { distance($0) < distance($1) } ?? Screen(frame: .zero, visible: .zero)
    }

    /// The card's rectangle for a window origin (the window minus its shadow margin).
    func card(at origin: NSPoint) -> NSRect {
        NSRect(origin: origin, size: size).insetBy(dx: margin, dy: margin)
    }

    private func center(_ rect: NSRect) -> NSPoint { NSPoint(x: rect.midX, y: rect.midY) }
}

/// The frontmost window of the app you're using, in screen coordinates. Works without any permission:
/// the window list says where windows are (it's their titles and contents that need permission).
enum FocusedWindow {
    static func frame() -> NSRect? {
        guard let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier,
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
                as? [[String: Any]] else { return nil }
        for info in windows {   // front to back
            guard (info[kCGWindowOwnerPID as String] as? pid_t) == pid,
                  (info[kCGWindowLayer as String] as? Int) == 0,
                  let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: bounds), rect.width > 50, rect.height > 50 else { continue }
            let mainHeight = NSScreen.screens.first?.frame.height ?? 0
            return NSRect(x: rect.minX, y: mainHeight - rect.maxY, width: rect.width, height: rect.height)
        }
        return nil
    }
}

/// Where the text cursor is in the app you're using, read through Accessibility.
enum Caret {
    static func rect() -> NSRect? {
        guard AXIsProcessTrusted() else { return nil }
        let system = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(system, 0.15)
        var focused: CFTypeRef?
        guard AXUIElementCopyAttributeValue(system, "AXFocusedUIElement" as CFString, &focused) == .success,
              let focused, CFGetTypeID(focused) == AXUIElementGetTypeID() else { return nil }
        let field = focused as! AXUIElement
        var range: CFTypeRef?
        guard AXUIElementCopyAttributeValue(field, "AXSelectedTextRange" as CFString, &range) == .success,
              let range else { return nil }
        var bounds: CFTypeRef?
        guard AXUIElementCopyParameterizedAttributeValue(field, "AXBoundsForRange" as CFString, range, &bounds) == .success,
              let bounds, CFGetTypeID(bounds) == AXValueGetTypeID() else { return nil }
        var rect = CGRect.zero
        guard AXValueGetValue(bounds as! AXValue, .cgRect, &rect), rect.height > 0, rect.origin != .zero else { return nil }
        let flipped = toAppKit(rect, mainHeight: NSScreen.screens.first?.frame.height ?? 0)
        return NSScreen.screens.contains { $0.frame.intersects(flipped) } ? flipped : nil
    }

    /// Accessibility measures from the top of the main screen; windows are placed from its bottom.
    /// The same formula works for every screen, including ones above or left of the main one.
    static func toAppKit(_ rect: CGRect, mainHeight: CGFloat) -> NSRect {
        NSRect(x: rect.minX, y: mainHeight - rect.maxY, width: max(rect.width, 1), height: rect.height)
    }
}

// MARK: - The popup

struct ClipboardBoard: View {
    @ObservedObject var store: ClipStore
    @ObservedObject var model: PopupModel
    let onChoose: @MainActor (ClipEntry, Bool) -> Void
    let onSettings: @MainActor () -> Void
    var onDrag: @MainActor (ClipEntry) -> Void = { _ in }
    @AppStorage("pasteAutomatically") private var pasteAutomatically = true
    @AppStorage("hidePasteNotice") private var hidePasteNotice = false

    var body: some View {
        let entries = store.entries
        let selected = model.selection(in: entries)?.id
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 22).padding(.top, 20).padding(.bottom, 6)
            if !model.canPaste && !hidePasteNotice {
                permissionNotice.padding(.horizontal, 22).padding(.top, 8).padding(.bottom, 4)
            }
            if entries.isEmpty {
                emptyState.padding(22)
                Spacer(minLength: 0)
            } else {
                list(entries, selected: selected)
            }
            settingsBar
                .padding(.horizontal, 22).padding(.top, 6).padding(.bottom, 20)
        }
        .background(PanelSurface())
        .padding(ClipboardPopup.margin)
        .frame(width: ClipboardPopup.size.width, height: ClipboardPopup.size.height)
        .environment(\.colorScheme, .light)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "list.clipboard")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Neu.ink)
                .frame(width: 38, height: 38)
                .background(Circle().neuPressed())
            Text("Clipboard")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Neu.ink)
            if store.paused {
                Text("Paused")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(Neu.ink)
                    .padding(.horizontal, 9).padding(.vertical, 3)
                    .background(Capsule().fill(Neu.accent))
            }
            Spacer()
            let canClear = store.entries.contains { !$0.pinned }
            Button("Clear all") { store.clearHistory() }
                .buttonStyle(NeuPillButtonStyle())
                .disabled(!canClear)
                .opacity(canClear ? 1 : 0.5)
        }
    }

    private func list(_ entries: [ClipEntry], selected: UUID?) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 18) {
                    ForEach(entries) { entry in
                        ClipTile(store: store, entry: entry, selected: entry.id == selected,
                                 pasteAutomatically: pasteAutomatically && model.canPaste, onChoose: onChoose,
                                 canPaste: model.canPaste,
                                 renaming: model.renamingID == entry.id,
                                 renameMessage: model.renamingID == entry.id ? model.renameMessage : nil,
                                 onStartRename: {
                                     model.selectedID = entry.id
                                     model.renameMessage = nil
                                     model.renamingID = entry.id
                                 },
                                 onDrag: { onDrag(entry) },
                                 onFinishRename: { name in
                                     guard let name else {
                                         model.renamingID = nil
                                         return
                                     }
                                     do {
                                         try store.rename(entry, to: name)
                                         model.renamingID = nil
                                         model.renameMessage = nil
                                     } catch {
                                         model.renameMessage = error.localizedDescription
                                     }
                                 })
                            .id(entry.id)
                    }
                }
                .padding(.horizontal, 22).padding(.vertical, 16)
            }
            .scrollIndicators(.never)
            // Cards fade out at the top and bottom edges. Painted over the list in the panel's own gray,
            // which looks the same as masking it but doesn't redraw the whole list off screen while scrolling.
            .overlay(alignment: .top) { edgeFade(from: .top) }
            .overlay(alignment: .bottom) { edgeFade(from: .bottom) }
            .onChange(of: model.selectedID) { _, id in
                guard let id else { return }
                withAnimation(.easeOut(duration: 0.15)) { proxy.scrollTo(id) }
            }
            .onChange(of: model.openCount) {
                if let first = entries.first { proxy.scrollTo(first.id, anchor: .top) }
            }
        }
    }

    private func edgeFade(from edge: UnitPoint) -> some View {
        LinearGradient(colors: [Neu.base, Neu.base.opacity(0)], startPoint: edge, endPoint: edge == .top ? .bottom : .top)
            .frame(height: 14)
            .allowsHitTesting(false)
    }

    /// Shown when macOS doesn't allow pasting for you, so clicking an item copies it and you press ⌘V.
    /// Without an administrator (a work Mac) that's how it stays, so the notice can be hidden for good.
    private var permissionNotice: some View {
        HStack(spacing: 10) {
            Circle().fill(Neu.accent).frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 2) {
                Text("Drag an item into your app").font(.system(size: 12, weight: .bold, design: .rounded))
                Text("Or click it and press ⌘V. Pasting with one click needs Accessibility, which an administrator has to allow.")
                    .font(.system(size: 10.5)).foregroundStyle(Neu.soft).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            Button("Allow") { ClipboardPopup.askForAccessibility() }
                .buttonStyle(NeuPillButtonStyle())
            Button { withAnimation(.easeOut(duration: 0.2)) { hidePasteNotice = true } } label: {
                Image(systemName: "xmark").foregroundStyle(Neu.soft)
            }
            .buttonStyle(NeuCircleButtonStyle())
            .help("Hide this. Settings still has the Allow button.")
        }
        .foregroundStyle(Neu.ink)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).neuPressed(depth: 0.8))
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "doc.on.clipboard").font(.system(size: 28, weight: .medium)).foregroundStyle(Neu.soft)
            Text("Nothing copied yet").font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(Neu.ink)
            Text("Copy some text, a picture, a link or a file, and it shows up here.")
                .font(.system(size: 12)).foregroundStyle(Neu.soft).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 26).padding(.vertical, 34)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).neuPressed())
    }

    private var settingsBar: some View {
        Button { onSettings() } label: {
            HStack(spacing: 10) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 30, height: 30)
                    .background(Circle().neuPressed(depth: 0.7))
                Text("Settings").font(.system(size: 13, weight: .semibold, design: .rounded))
                Spacer()
                Text(pasteAutomatically && model.canPaste ? "↩ Paste   ⌘P Pin   ⌫ Delete" : "↩ Copy   ⌘P Pin   ⌫ Delete")
                    .font(.system(size: 11, weight: .medium)).foregroundStyle(Neu.soft)
                    .lineLimit(1).fixedSize()
            }
            .foregroundStyle(Neu.ink)
            .padding(.leading, 8).padding(.trailing, 16)
            .frame(height: 46)
            .contentShape(Capsule())
        }
        .buttonStyle(NeuSurfaceButtonStyle(radius: 23))
    }
}

// MARK: - One copied item

struct ClipTile: View {
    let store: ClipStore
    let entry: ClipEntry
    let selected: Bool
    let pasteAutomatically: Bool
    let onChoose: @MainActor (ClipEntry, Bool) -> Void
    var canPaste = true                 // macOS lets this app press ⌘V for you
    var renaming = false
    var renameMessage: String?
    var onStartRename: @MainActor () -> Void = {}
    var onDrag: @MainActor () -> Void = {}
    var onFinishRename: @MainActor (String?) -> Void = { _ in }
    @State private var hovered = false
    @State private var draftName = ""
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                if selected {
                    Capsule().fill(Neu.accent).frame(width: 14, height: 4)
                }
                Text((store.isVideo(entry) ? "Video" : entry.kind.label).uppercased())
                    .font(.system(size: 11.5, weight: .black, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(Neu.ink)
                if entry.pinned {
                    Image(systemName: "pin.fill").font(.system(size: 9, weight: .bold)).foregroundStyle(Neu.accent)
                }
            }
            if renaming {
                nameField
            } else if let name = entry.customName {
                Text(name).font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(Neu.ink).lineLimit(2)
            }
            content
            meta
        }
        .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .neuSurface(pressed: selected))
        // The buttons sit in the empty space right of the label, over the card, so showing them on hover
        // never moves or rewraps the content
        .overlay(alignment: .topTrailing) {
            if hovered || selected { controls.padding(.top, 6).padding(.trailing, 10) }
        }
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onHover { hovered = $0 }
        .onTapGesture { if !renaming { onChoose(entry, false) } }
        // Hold and drag it into any app to drop it there, like a file into a chat
        .gesture(DragGesture(minimumDistance: 5).onChanged { _ in if !renaming { onDrag() } })
        .contextMenu { menuItems }
        .animation(.easeOut(duration: 0.15), value: hovered)
        .animation(.easeOut(duration: 0.15), value: selected)
    }

    private func picture(_ image: NSImage, playable: Bool = false) -> some View {
        Image(nsImage: image)
            .resizable()
            .scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                if playable {
                    Image(systemName: "play.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.black.opacity(0.45)))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: 150)
            .padding(7)
            .background(RoundedRectangle(cornerRadius: 15, style: .continuous).neuPressed(depth: 0.8))
    }

    private var fileName: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.title).font(.system(size: 13, weight: .semibold)).foregroundStyle(Neu.ink).lineLimit(2)
            Text(entry.detail).font(.system(size: 11)).foregroundStyle(Neu.soft).lineLimit(1)
        }
    }

    @ViewBuilder private var content: some View {
        switch entry.kind {
        case .image:
            if let image = store.thumbnail(for: entry) {
                picture(image)
            } else {
                Text(entry.title).font(.system(size: 13)).foregroundStyle(Neu.ink)
            }
        case .file:
            if let preview = store.thumbnail(for: entry) {
                // a screen recording: a frame of it, then its name
                VStack(alignment: .leading, spacing: 8) {
                    picture(preview, playable: store.isVideo(entry))
                    fileName
                }
            } else {
                HStack(spacing: 12) {
                    Image(nsImage: store.fileIcon(for: entry))
                        .resizable().frame(width: 26, height: 26)
                        .frame(width: 42, height: 42)
                        .background(Circle().neuPressed(depth: 0.8))
                    fileName
                }
            }
        case .color:
            HStack(spacing: 12) {
                Circle()
                    .fill(Color(nsColor: store.color(for: entry) ?? .gray))
                    .frame(width: 34, height: 34)
                    .padding(4)
                    .background(Circle().neuSurface(pressed: false, depth: 0.6))
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title).font(.system(size: 14, weight: .bold, design: .monospaced)).foregroundStyle(Neu.ink)
                    Text(entry.detail).font(.system(size: 11)).foregroundStyle(Neu.soft)
                }
            }
        case .link:
            HStack(spacing: 12) {
                Image(systemName: "globe")
                    .font(.system(size: 17, weight: .medium)).foregroundStyle(Neu.ink)
                    .frame(width: 42, height: 42)
                    .background(Circle().neuPressed(depth: 0.8))
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.detail).font(.system(size: 13, weight: .semibold)).foregroundStyle(Neu.ink)
                    Text(entry.title).font(.system(size: 11.5)).foregroundStyle(Neu.soft).lineLimit(2)
                }
            }
        case .other:
            HStack(spacing: 12) {
                Image(systemName: "shippingbox")
                    .font(.system(size: 16, weight: .medium)).foregroundStyle(Neu.ink)
                    .frame(width: 42, height: 42)
                    .background(Circle().neuPressed(depth: 0.8))
                Text(entry.title).font(.system(size: 13)).foregroundStyle(Neu.ink).lineLimit(2)
            }
        case .text, .richText:
            Text(entry.title)
                .font(.system(size: 13))
                .foregroundStyle(Neu.ink)
                .lineLimit(4)
                .lineSpacing(2)
        }
    }

    /// Editing the name right on the card. Files on your Mac are renamed too; their extension stays.
    private var nameField: some View {
        let file = store.localFile(for: entry)
        let hint = file == nil ? "↩ to save, esc to cancel" : "Renames the file on your Mac too. ↩ to save, esc to cancel"
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 2) {
                TextField(file == nil ? "Name" : "File name", text: $draftName)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Neu.ink)
                    .focused($nameFocused)
                    .onSubmit { onFinishRename(draftName) }
                    .onExitCommand { onFinishRename(nil) }
                if let file, !file.pathExtension.isEmpty {
                    Text("." + file.pathExtension).font(.system(size: 13, weight: .semibold)).foregroundStyle(Neu.soft)
                }
            }
            .padding(.horizontal, 11)
            .frame(height: 32)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).neuPressed(depth: 0.6))
            Text(renameMessage ?? hint)
                .font(.system(size: 10.5, weight: renameMessage == nil ? .regular : .semibold))
                .foregroundStyle(renameMessage == nil ? Neu.soft : Color(hex: 0xC2410C))
        }
        .padding(.trailing, 64)
        .onAppear {
            draftName = file.map { $0.deletingPathExtension().lastPathComponent } ?? entry.customName ?? ""
            DispatchQueue.main.async { nameFocused = true }
        }
    }

    private var meta: some View {
        HStack(spacing: 5) {
            if let icon = store.appIcon(entry.appBundleID) {
                Image(nsImage: icon).resizable().frame(width: 13, height: 13)
            }
            Text([entry.appName, timeAgo(entry.date)].compactMap { $0 }.joined(separator: " · ")).lineLimit(1)
        }
        .font(.system(size: 11))
        .foregroundStyle(Neu.soft)
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Button { store.togglePin(entry) } label: {
                Image(systemName: entry.pinned ? "pin.slash.fill" : "pin.fill")
                    .foregroundStyle(entry.pinned ? Neu.accent : Neu.ink)
            }
            .buttonStyle(NeuCircleButtonStyle())
            .help(entry.pinned ? "Unpin" : "Pin")
            Menu { menuItems } label: {
                Image(systemName: "ellipsis").font(.system(size: 11, weight: .bold)).foregroundStyle(Neu.ink)
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .frame(width: 28, height: 28)
            .background(Circle().neuSurface(pressed: false, depth: 0.5))
            .help("More")
        }
    }

    @ViewBuilder private var menuItems: some View {
        if canPaste {
            Button(pasteAutomatically ? "Paste" : "Copy") { onChoose(entry, false) }
            Button(pasteAutomatically ? "Copy Only" : "Paste") { onChoose(entry, true) }
        } else {
            Button("Copy") { onChoose(entry, false) }
        }
        Button(entry.pinned ? "Unpin" : "Pin") { store.togglePin(entry) }
        Button("Rename…") { onStartRename() }
        if entry.kind == .file {
            Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting(store.fileURLs(for: entry)) }
        }
        if entry.kind == .link, let url = URL(string: entry.title) {
            Button("Open Link") { NSWorkspace.shared.open(url) }
        }
        Divider()
        Button("Delete", role: .destructive) { store.delete(entry) }
    }
}

func timeAgo(_ date: Date) -> String {
    let seconds = Date().timeIntervalSince(date)
    if seconds < 60 { return "just now" }
    if seconds < 3600 { return "\(Int(seconds / 60)) min ago" }
    if Calendar.current.isDateInToday(date) { return "\(Int(seconds / 3600)) h ago" }
    if Calendar.current.isDateInYesterday(date) { return "yesterday" }
    return date.formatted(.dateTime.month(.abbreviated).day().locale(Locale(identifier: "en_US")))
}

// MARK: - Neumorphic look

/// The colors of the soft style: one light gray for everything, white light from the top left,
/// a gray-blue shadow to the bottom right, dark gray text and a warm yellow accent.
enum Neu {
    static let base = Color(hex: 0xE6E9EF)
    static let shade = Color(hex: 0xA6ABBD)
    static let ink = Color(hex: 0x3C4252)
    static let soft = Color(hex: 0x8A90A2)
    static let accent = Color(hex: 0xF2B93B)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: opacity)
    }
}

extension Shape {
    /// Raised out of the background, or pressed into it.
    @ViewBuilder func neuSurface(pressed: Bool, depth: CGFloat = 1) -> some View {
        if pressed {
            neuPressed(depth: depth)
        } else {
            fill(Neu.base)
                .shadow(color: Neu.shade.opacity(0.75), radius: 8 * depth, x: 6 * depth, y: 6 * depth)
                .shadow(color: .white, radius: 8 * depth, x: -6 * depth, y: -6 * depth)
        }
    }

    /// A well pressed into the background: shadow inside on the top left, light inside on the bottom right.
    func neuPressed(depth: CGFloat = 1) -> some View {
        fill(Neu.base
            .shadow(.inner(color: Neu.shade.opacity(0.8), radius: 4 * depth, x: 3 * depth, y: 3 * depth))
            .shadow(.inner(color: .white, radius: 4 * depth, x: -3 * depth, y: -3 * depth)))
    }
}

/// The card everything sits on. It floats over the desktop, so it also casts an ordinary drop shadow.
struct PanelSurface: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 30, style: .continuous)
        shape
            .fill(Neu.base)
            .overlay(shape.strokeBorder(LinearGradient(colors: [.white, .white.opacity(0)], startPoint: .top, endPoint: .center),
                                        lineWidth: 1))
            .shadow(color: .black.opacity(0.22), radius: 20, y: 10)
    }
}

/// A raised surface that presses in while you click it.
struct NeuSurfaceButtonStyle: ButtonStyle {
    var radius: CGFloat
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .neuSurface(pressed: configuration.isPressed, depth: 0.7))
    }
}

struct NeuPillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(Neu.ink)
            .padding(.horizontal, 15)
            .frame(height: 32)
            .background(Capsule().neuSurface(pressed: configuration.isPressed, depth: 0.55))
    }
}

struct NeuCircleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .bold))
            .frame(width: 28, height: 28)
            .background(Circle().neuSurface(pressed: configuration.isPressed, depth: 0.5))
    }
}

extension ClipboardPopup: NSDraggingSource {
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        context == .outsideApplication ? .copy : []
    }

    func draggingSession(_ session: NSDraggingSession, willBeginAt screenPoint: NSPoint) {
        // Get out of the way, so it can be dropped into whatever is behind the clipboard
        panel.ignoresMouseEvents = true
        panel.alphaValue = 0
    }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        dragging = false
        panel.ignoresMouseEvents = false
        panel.alphaValue = 1
        let entry = draggedEntry
        draggedEntry = nil
        guard !operation.isEmpty, let entry else {
            // Let go where nothing takes it: the clipboard comes back, so you can try again
            Log.write("drag cancelled")
            if panel.isVisible { panel.makeKeyAndOrderFront(nil) }
            return
        }
        let app = NSWorkspace.shared.frontmostApplication?.localizedName ?? "?"
        Log.write("dragged \(entry.kind.rawValue) out (app in front: \(app))")
        store.moveToTop(entry.id)
        hide()
    }
}
```

### `Sources/ClipboardShelf/HotKey.swift`

```swift
import AppKit
import Carbon.HIToolbox

// The keyboard shortcut that opens the clipboard popup. ⌃V by default, and you can change it in Settings.
//
// Shortcuts with fn need a keyboard event tap, which macOS only allows with Accessibility permission.
// Shortcuts with ⌃ ⌥ ⌘ instead use the system's hot key service, which needs no permission.
// The same event tap also switches the input source when you press ⌘⇧ together and let go, and sends
// scrolling to the clipboard popup while it's open, wherever the pointer is.

/// One key plus modifier keys (fn, ⌃, ⌥, ⇧, ⌘).
struct Shortcut: Codable, Equatable, Sendable {
    var keyCode: UInt16
    var modifiers: UInt
    var keyLabel: String

    static let standard = Shortcut(
        keyCode: UInt16(kVK_ANSI_V), modifiers: NSEvent.ModifierFlags.control.rawValue, keyLabel: "V")

    static let modifierKeys: NSEvent.ModifierFlags = [.function, .control, .option, .shift, .command]

    var flags: NSEvent.ModifierFlags { Self.relevantFlags(modifiers, keyCode: keyCode) }
    var usesFn: Bool { flags.contains(.function) }

    var display: String {
        var text = flags.contains(.function) ? "fn " : ""
        if flags.contains(.control) { text += "⌃" }
        if flags.contains(.option) { text += "⌥" }
        if flags.contains(.shift) { text += "⇧" }
        if flags.contains(.command) { text += "⌘" }
        return text + keyLabel
    }

    /// F-keys can be used alone. Other keys need fn, ⌃, ⌥ or ⌘ so normal typing isn't swallowed.
    static let functionKeys: Set<UInt16> = [122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111, 105, 107, 113, 106, 64, 79, 80, 90]
    /// Arrow keys, F-keys and a few others always report fn, so fn can't be part of a shortcut with them.
    static let keysWithBuiltInFn: Set<UInt16> = functionKeys.union([123, 124, 125, 126, 115, 116, 117, 119, 121, 114])

    static func relevantFlags(_ raw: UInt, keyCode: UInt16) -> NSEvent.ModifierFlags {
        var flags = NSEvent.ModifierFlags(rawValue: raw).intersection(modifierKeys)
        if keysWithBuiltInFn.contains(keyCode) { flags.remove(.function) }
        return flags
    }

    func matches(keyCode: UInt16, rawFlags: UInt) -> Bool {
        keyCode == self.keyCode && Self.relevantFlags(rawFlags, keyCode: keyCode) == flags
    }

    /// Makes a shortcut from a key press, or nil when the key needs a modifier and has none.
    static func from(keyCode: UInt16, rawFlags: UInt, characters: String?) -> Shortcut? {
        let flags = relevantFlags(rawFlags, keyCode: keyCode)
        let hasModifier = !flags.intersection([.function, .control, .option, .command]).isEmpty
        guard hasModifier || functionKeys.contains(keyCode) else { return nil }
        return Shortcut(keyCode: keyCode, modifiers: flags.rawValue, keyLabel: keyName(keyCode, fallback: characters))
    }

    static func keyName(_ keyCode: UInt16, fallback: String?) -> String {
        if let name = specialKeyNames[keyCode] { return name }
        if let character = KeyboardLayout.character(for: keyCode) { return character.uppercased() }
        if let fallback, !fallback.isEmpty { return fallback.uppercased() }
        return "Key \(keyCode)"
    }

    static let specialKeyNames: [UInt16: String] = [
        36: "↩", 48: "⇥", 49: "Space", 51: "⌫", 53: "⎋", 117: "⌦", 76: "⌤",
        123: "←", 124: "→", 125: "↓", 126: "↑", 115: "Home", 119: "End", 116: "Page Up", 121: "Page Down", 114: "Help",
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7", 100: "F8", 101: "F9", 109: "F10",
        103: "F11", 111: "F12", 105: "F13", 107: "F14", 113: "F15", 106: "F16", 64: "F17", 79: "F18", 80: "F19", 90: "F20",
    ]

    static func load() -> Shortcut {
        guard let data = UserDefaults.standard.data(forKey: "shortcut"),
              let shortcut = try? JSONDecoder().decode(Shortcut.self, from: data) else { return .standard }
        return shortcut
    }

    func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(self), forKey: "shortcut")
    }
}

enum KeyboardLayout {
    /// The character a key types on the current keyboard layout, without modifiers.
    static func character(for keyCode: UInt16) -> String? {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let pointer = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        let layoutData = Unmanaged<CFData>.fromOpaque(pointer).takeUnretainedValue() as Data
        var deadKeyState: UInt32 = 0
        var characters = [UniChar](repeating: 0, count: 4)
        let capacity = characters.count
        var length = 0
        let status = layoutData.withUnsafeBytes { raw -> OSStatus in
            guard let layout = raw.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return -1 }
            return UCKeyTranslate(layout, keyCode, UInt16(kUCKeyActionDisplay), 0, UInt32(LMGetKbdType()),
                                  OptionBits(kUCKeyTranslateNoDeadKeysMask), &deadKeyState, capacity, &length, &characters)
        }
        guard status == noErr, length > 0 else { return nil }
        let text = String(utf16CodeUnits: characters, count: length)
        return text.trimmingCharacters(in: .whitespacesAndNewlines.union(.controlCharacters)).isEmpty ? nil : text
    }

    /// The key that types this letter (V isn't on the same key in every keyboard layout).
    static func keyCode(typing letter: String) -> UInt16? {
        (0..<128).map(UInt16.init).first { character(for: $0)?.lowercased() == letter }
    }
}

/// What the keyboard callbacks read. They run on the main thread, like the rest of the app.
final class HotKeyState: @unchecked Sendable {
    var shortcut = Shortcut.standard
    var tap: CFMachPort?
    var swallowedKeyCode: Int64?
    var onPress: (@MainActor () -> Void)?
    var onInputSwitch: (@MainActor () -> Void)? = { InputSwitcher.switchToNext() }
    var switchInput = false
    var scrollFrame: CGRect?                       // the open clipboard popup, in event coordinates
    var onForeignScroll: ((CGEvent) -> Void)?      // gets scrolling done outside it
    private var chordArmed = false
    private var chordStart: TimeInterval = 0

    func fire() {
        DispatchQueue.main.async { MainActor.assumeIsolated { self.onPress?() } }
    }

    /// ⌘⇧ pressed together and let go, with no other key or click in between, switches the input source.
    func modifiersChanged(_ cgFlags: CGEventFlags) {
        let flags = NSEvent.ModifierFlags(rawValue: UInt(cgFlags.rawValue)).intersection(Shortcut.modifierKeys)
        let commandShift: NSEvent.ModifierFlags = [.command, .shift]
        let now = ProcessInfo.processInfo.systemUptime
        if flags == commandShift {
            if !chordArmed {
                chordArmed = true
                chordStart = now
            }
        } else if chordArmed {
            chordArmed = false
            // Let go of ⌘ or ⇧ (not added another modifier), and not after holding them for long
            if flags.isSubset(of: commandShift), now - chordStart < 1.5 {
                DispatchQueue.main.async { MainActor.assumeIsolated { self.onInputSwitch?() } }
            }
        }
    }

    /// Another key or a click while ⌘⇧ is held means it's a shortcut like ⌘⇧4, not an input switch.
    func cancelChord() {
        chordArmed = false
    }
}

/// Sees every key press (needs Accessibility). Swallows the shortcut so the app in front doesn't also get it.
private func keyTapCallback(_ proxy: CGEventTapProxy, _ type: CGEventType, _ event: CGEvent,
                            _ info: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    let pass = Unmanaged.passUnretained(event)
    guard let info else { return pass }
    let state = Unmanaged<HotKeyState>.fromOpaque(info).takeUnretainedValue()
    switch type {
    case .tapDisabledByTimeout, .tapDisabledByUserInput:
        if let tap = state.tap { CGEvent.tapEnable(tap: tap, enable: true) }
        return pass
    case .flagsChanged:
        if state.switchInput { state.modifiersChanged(event.flags) }
        return pass
    case .scrollWheel:
        // While the clipboard is open, scrolling elsewhere scrolls the clipboard instead of the window behind it
        guard let frame = state.scrollFrame, let forward = state.onForeignScroll, !frame.contains(event.location) else { return pass }
        forward(event)
        return nil
    case .leftMouseDown, .rightMouseDown, .otherMouseDown:
        state.cancelChord()
        return pass
    case .keyDown:
        state.cancelChord()
        let code = event.getIntegerValueField(.keyboardEventKeycode)
        guard state.shortcut.usesFn,
              state.shortcut.matches(keyCode: UInt16(truncatingIfNeeded: code), rawFlags: UInt(event.flags.rawValue))
        else { return pass }
        state.swallowedKeyCode = code
        if event.getIntegerValueField(.keyboardEventAutorepeat) == 0 { state.fire() }
        return nil
    case .keyUp:
        let code = event.getIntegerValueField(.keyboardEventKeycode)
        guard state.swallowedKeyCode == code else { return pass }
        state.swallowedKeyCode = nil
        return nil
    default:
        return pass
    }
}

/// Called by the system hot key service for shortcuts without fn.
private func hotKeyCallback(_ next: EventHandlerCallRef?, _ event: EventRef?, _ info: UnsafeMutableRawPointer?) -> OSStatus {
    guard let info else { return OSStatus(eventNotHandledErr) }
    Unmanaged<HotKeyState>.fromOpaque(info).takeUnretainedValue().fire()
    return noErr
}

@MainActor
final class HotKeyCenter: ObservableObject {
    @Published private(set) var shortcut: Shortcut
    @Published private(set) var waitingForPermission = false
    @Published private(set) var isRecording = false
    @Published var message = ""
    @Published var switchesInput = UserDefaults.standard.bool(forKey: "commandShiftSwitchesInput") {
        didSet {
            UserDefaults.standard.set(switchesInput, forKey: "commandShiftSwitchesInput")
            stop()
            state.switchInput = switchesInput
            start()
        }
    }

    var onPress: @MainActor () -> Void {
        get { state.onPress ?? {} }
        set { state.onPress = newValue }
    }

    private let state = HotKeyState()
    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?
    private var tapSource: CFRunLoopSource?
    private var retryTimer: Timer?
    private var pollTimer: Timer?
    private var lastPolledFlags: NSEvent.ModifierFlags = []
    private var lastPresses: UInt32 = 0
    private var recorder: Any?

    init(shortcut: Shortcut) {
        self.shortcut = shortcut
        state.switchInput = switchesInput
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), hotKeyCallback, 1, &spec,
                            Unmanaged.passUnretained(state).toOpaque(), &handlerRef)
    }

    /// Turns a shortcut on. Returns false if another app already uses it.
    @discardableResult
    func use(_ newShortcut: Shortcut) -> Bool {
        stop()
        shortcut = newShortcut
        state.shortcut = newShortcut
        return start()
    }

    @discardableResult
    private func start() -> Bool {
        let registered = shortcut.usesFn || registerHotKey()
        // The key listener is needed for fn shortcuts, ⌘⇧ input switching and scrolling the clipboard
        if startTap() {
            waitingForPermission = false
            return registered
        }
        // No Accessibility permission (on a work Mac, only an administrator can give it): ⌘⇧ still works,
        // by watching the modifier keys instead. Keep trying quietly in case the permission is given later.
        // macOS's prompt only appears when you press Allow in the clipboard or in Settings, never by itself.
        waitingForPermission = true
        startPolling()
        let timer = Timer(timeInterval: 1.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.startTap() else { return }
                self.stopPolling()
                self.waitingForPermission = false
                self.retryTimer?.invalidate()
                self.retryTimer = nil
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        retryTimer = timer
        return registered
    }

    private func startTap() -> Bool {
        guard state.tap == nil else { return true }
        let types: [CGEventType] = [.keyDown, .keyUp, .flagsChanged, .leftMouseDown, .rightMouseDown, .otherMouseDown, .scrollWheel]
        let mask = types.reduce(CGEventMask(0)) { $0 | CGEventMask(1 << $1.rawValue) }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap, eventsOfInterest: mask,
            callback: keyTapCallback, userInfo: Unmanaged.passUnretained(state).toOpaque()) else { return false }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        state.tap = tap
        tapSource = source
        return true
    }

    private func registerHotKey() -> Bool {
        var carbonFlags: UInt32 = 0
        if shortcut.flags.contains(.command) { carbonFlags |= UInt32(cmdKey) }
        if shortcut.flags.contains(.option) { carbonFlags |= UInt32(optionKey) }
        if shortcut.flags.contains(.control) { carbonFlags |= UInt32(controlKey) }
        if shortcut.flags.contains(.shift) { carbonFlags |= UInt32(shiftKey) }
        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(UInt32(shortcut.keyCode), carbonFlags, EventHotKeyID(signature: 0x4353_4846, id: 1),
                                         GetApplicationEventTarget(), 0, &ref)
        guard status == noErr, let ref else { return false }
        hotKeyRef = ref
        return true
    }

    // MARK: ⌘⇧ without Accessibility

    /// Reading which modifier keys are down, and how many keys and clicks there have been, needs no
    /// permission (unlike seeing which keys they were). That's enough for ⌘⇧: arm when exactly ⌘ and ⇧
    /// are down, switch when they're let go, and cancel if the key or click count moved in between
    /// (⌘⇧4, ⌘⇧Z and so on). It looks a few dozen times a second, more often while ⌘ or ⇧ is down.
    private func startPolling() {
        guard pollTimer == nil, state.switchInput else { return }
        lastPolledFlags = Self.modifiersDown()
        lastPresses = Self.pressCount()
        schedulePoll(after: 0.05)
    }

    private func stopPolling() {
        pollTimer?.invalidate()
        pollTimer = nil
    }

    private func schedulePoll(after delay: TimeInterval) {
        let timer = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.poll() }
        }
        timer.tolerance = delay / 5
        RunLoop.main.add(timer, forMode: .common)
        pollTimer = timer
    }

    private func poll() {
        guard pollTimer != nil else { return }
        let flags = Self.modifiersDown()
        let presses = Self.pressCount()
        let pressed = presses != lastPresses
        lastPresses = presses
        // A key or click while ⌘⇧ was held (cancel before looking at the release)...
        if pressed { state.cancelChord() }
        if flags != lastPolledFlags {
            lastPolledFlags = flags
            state.modifiersChanged(CGEventFlags(rawValue: UInt64(flags.rawValue)))
        }
        // ...or in the same moment ⌘⇧ went down (cancel after arming)
        if pressed { state.cancelChord() }
        schedulePoll(after: flags.isDisjoint(with: [.command, .shift]) ? 0.05 : 0.015)
    }

    private static func modifiersDown() -> NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(rawValue: UInt(CGEventSource.flagsState(.combinedSessionState).rawValue))
            .intersection(Shortcut.modifierKeys)
    }

    private static func pressCount() -> UInt32 {
        [CGEventType.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown]
            .reduce(UInt32(0)) { $0 &+ CGEventSource.counterForEventType(.combinedSessionState, eventType: $1) }
    }

    private func stop() {
        stopPolling()
        retryTimer?.invalidate()
        retryTimer = nil
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
        }
        if let tap = state.tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            if let tapSource { CFRunLoopRemoveSource(CFRunLoopGetMain(), tapSource, .commonModes) }
            CFMachPortInvalidate(tap)
            state.tap = nil
            tapSource = nil
        }
    }

    /// While the clipboard popup is open, scrolling outside `frame` goes to `handler`. Pass nil to stop.
    func redirectScrolling(to frame: CGRect?, handler: ((CGEvent) -> Void)?) {
        state.scrollFrame = frame
        state.onForeignScroll = handler
    }

    // MARK: Recording a new shortcut in Settings

    func startRecording() {
        guard recorder == nil else { return }
        stop()   // so pressing the current shortcut can be recorded too
        isRecording = true
        message = "Press the new shortcut. Esc cancels."
        recorder = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.record(event)
            return nil
        }
    }

    private func record(_ event: NSEvent) {
        let flags = Shortcut.relevantFlags(event.modifierFlags.rawValue, keyCode: event.keyCode)
        if event.keyCode == UInt16(kVK_Escape), flags.isEmpty {
            finishRecording(with: nil)
            return
        }
        guard let new = Shortcut.from(keyCode: event.keyCode, rawFlags: event.modifierFlags.rawValue,
                                      characters: event.charactersIgnoringModifiers) else {
            NSSound.beep()
            message = "Hold fn, ⌃, ⌥ or ⌘ while pressing the key (for example ⌃V or ⌥⌘V)."
            return
        }
        finishRecording(with: new)
    }

    func finishRecording(with new: Shortcut?) {
        if let recorder { NSEvent.removeMonitor(recorder) }
        recorder = nil
        isRecording = false
        message = ""
        guard let new, new != shortcut else {
            start()
            return
        }
        let old = shortcut
        if use(new) {
            new.save()
        } else {
            use(old)
            message = "\(new.display) is already used by another app. Try a different one."
        }
    }

    func resetToStandard() {
        if use(.standard) { Shortcut.standard.save() }
        message = ""
    }
}

enum Paster {
    /// Presses ⌘V for you, so the chosen item lands in the text field you were typing in, in any app.
    /// Needs Accessibility permission. Done the way Maccy does it: keys you're still holding (like ⌃ from ⌃V)
    /// are held back for a moment so the app sees a clean ⌘V, and the left-⌘ bit is set for apps that check it.
    static func pressCommandV() {
        let key = CGKeyCode(KeyboardLayout.keyCode(typing: "v") ?? UInt16(kVK_ANSI_V))
        let source = CGEventSource(stateID: .combinedSessionState)
        source?.setLocalEventsFilterDuringSuppressionState(
            [.permitLocalMouseEvents, .permitSystemDefinedEvents], state: .eventSuppressionStateSuppressionInterval)
        let commandFlags = CGEventFlags(rawValue: CGEventFlags.maskCommand.rawValue | 0x8)
        for isDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: isDown)
            event?.flags = commandFlags
            event?.post(tap: .cgSessionEventTap)
        }
    }
}

/// A short log of what happened, in ~/Library/Logs/Clipboard Shelf.log, to find out why something didn't work.
enum Log {
    static let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/Clipboard Shelf.log")

    static func write(_ message: String) {
        let line = "\(Date().formatted(.iso8601)) \(message)\n"
        guard let data = line.data(using: .utf8) else { return }
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            // Keep it small: start over once it passes 200 KB
            if (try? handle.seekToEnd()) ?? 0 > 200_000 { try? handle.truncate(atOffset: 0) }
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url)
        }
    }
}
```

### `Sources/ClipboardShelf/InputSwitcher.swift`

```swift
import AppKit
import Carbon

// Switches to the next input source (for example U.S. ⇄ Pinyin) when you press ⌘⇧ together and let go.
// macOS can't do this itself: its own shortcuts always need a letter or other key besides ⌘ and ⇧.
//
// Chinese, Japanese, Korean and Vietnamese input methods have a macOS bug: switching to them from
// another app changes the menu bar icon, but typing stays in English. Like the Input menu, this asks
// the app you're typing in to make the switch itself, and if that fails it briefly takes the keyboard
// focus and gives it back, which also makes the switch stick.
// Both ideas come from macism by laishulu (MIT License): https://github.com/laishulu/macism

@MainActor
enum InputSwitcher {
    static func switchToNext() {
        let sources = selectableSources()
        guard sources.count > 1 else { return }
        let current = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
        let index = sources.firstIndex { id(of: $0) == id(of: current) } ?? -1
        select(sources[(index + 1) % sources.count])
    }

    /// The input sources you've added in System Settings › Keyboard › Input Sources.
    static func selectableSources() -> [TISInputSource] {
        let filter = [kTISPropertyInputSourceCategory as String: kTISCategoryKeyboardInputSource as String,
                      kTISPropertyInputSourceIsSelectCapable as String: true] as CFDictionary
        guard let list = TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource] else { return [] }
        return list.filter { property(of: $0, kTISPropertyInputSourceIsEnabled) as? Bool ?? false }
    }

    static func id(of source: TISInputSource) -> String {
        property(of: source, kTISPropertyInputSourceID) as? String ?? ""
    }

    static func name(of source: TISInputSource) -> String {
        property(of: source, kTISPropertyLocalizedName) as? String ?? id(of: source)
    }

    private static func property(of source: TISInputSource, _ key: CFString) -> AnyObject? {
        guard let pointer = TISGetInputSourceProperty(source, key) else { return nil }
        return Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
    }

    private static func isCJKV(_ source: TISInputSource) -> Bool {
        guard let language = (property(of: source, kTISPropertyInputSourceLanguages) as? [String])?.first else { return false }
        return ["ko", "ja", "vi"].contains(language) || language.hasPrefix("zh")
    }

    private static func select(_ source: TISInputSource) {
        guard isCJKV(source) else {
            TISSelectInputSource(source)
            return
        }
        if FocusedAppSwitch.select(source) { return }
        TISSelectInputSource(source)
        flickFocus()
    }

    /// Takes the keyboard focus for a moment with a tiny window, then hands it back to the app you were in.
    private static func flickFocus() {
        let previous = NSWorkspace.shared.frontmostApplication
        guard let screen = NSScreen.main else { return }
        let frame = screen.visibleFrame
        let window = NSWindow(contentRect: NSRect(x: frame.maxX - 11, y: frame.minY + 8, width: 3, height: 3),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.level = .screenSaver
        window.alphaValue = 0.01
        window.collectionBehavior = [.canJoinAllSpaces, .stationary]
        window.makeKeyAndOrderFront(nil)
        NSApp.activate()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {   // macOS 26 needs about 150 ms
            MainActor.assumeIsolated {
                window.orderOut(nil)
                previous?.activate()
            }
        }
    }
}

/// Asks the app that has the keyboard to select an input source, the way the Input menu does.
/// Uses private macOS functions looked up at run time; returns false if anything is missing or fails.
private enum FocusedAppSwitch {
    typealias KeyFocusFn = @convention(c) (UnsafeMutablePointer<ProcessSerialNumber>, UnsafeMutablePointer<DarwinBoolean>) -> Int32
    typealias PSNToPIDFn = @convention(c) (UnsafePointer<ProcessSerialNumber>, UnsafeMutablePointer<pid_t>) -> OSStatus
    typealias RemotePortFn = @convention(c) (CFAllocator?, CFString, pid_t) -> Unmanaged<CFMessagePort>?
    typealias FlattenFn = @convention(c) (TISInputSource, UnsafeMutablePointer<Unmanaged<AnyObject>?>) -> DarwinBoolean

    static func symbol<T>(_ name: String, _: T.Type) -> T? {
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), name).map { unsafeBitCast($0, to: T.self) }
    }

    /// The app that receives key presses (not always the frontmost one).
    static func keyFocusPID() -> pid_t? {
        guard let keyFocus = symbol("CPSGetKeyFocusProcess", KeyFocusFn.self),
              let toPID = symbol("GetProcessPID", PSNToPIDFn.self) else { return nil }
        var psn = ProcessSerialNumber()
        var ignored: DarwinBoolean = false
        var pid: pid_t = -1
        guard keyFocus(&psn, &ignored) == 0, toPID(&psn, &pid) == noErr, pid > 0 else { return nil }
        return pid
    }

    static func select(_ source: TISInputSource) -> Bool {
        guard let remotePort = symbol("CFMessagePortCreatePerProcessRemote", RemotePortFn.self),
              let flatten = symbol("_CreateFlattenedInputSource", FlattenFn.self),
              let pid = keyFocusPID(), pid != getpid() else { return false }
        var flatRef: Unmanaged<AnyObject>?
        guard flatten(source, &flatRef).boolValue, let flat = flatRef?.takeRetainedValue() else { return false }
        let request = ["tsmInputSourceSelectedInpSrcKey": flat] as CFDictionary
        guard let data = CFPropertyListCreateData(nil, request, .xmlFormat_v1_0, 0, nil)?.takeRetainedValue(),
              let port = remotePort(nil, "com.apple.tsm.portname" as CFString, pid)?.takeRetainedValue() else { return false }
        var reply: Unmanaged<CFData>?
        let status = CFMessagePortSendRequest(port, 7, data, 0.3, 0.3, CFRunLoopMode.defaultMode.rawValue, &reply)
        guard status == kCFMessagePortSuccess else { return false }
        if let replyData = reply?.takeRetainedValue(),
           let dict = CFPropertyListCreateWithData(nil, replyData, 0, nil, nil)?.takeRetainedValue() as? [String: Any],
           let error = dict["tsmInputModeReplyToServerErrorKey"] as? Int, error != 0 {
            return false
        }
        return true
    }
}
```

### `Sources/ClipboardShelf/SettingsView.swift`

```swift
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: ClipStore
    @ObservedObject var hotKeys: HotKeyCenter
    @AppStorage("pasteAutomatically") private var pasteAutomatically = true
    @AppStorage("historySize") private var historySize = 50
    @AppStorage("addScreenCaptures") private var addScreenCaptures = true
    @AppStorage("popupPlacement") private var placement = ClipboardPopup.Placement.textCursor.rawValue
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var trusted = AXIsProcessTrusted()
    @State private var confirmClear = false
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Form {
            Section("Clipboard history") {
                LabeledContent("Shortcut") {
                    HStack(spacing: 8) {
                        Button(hotKeys.isRecording ? "Press keys…" : hotKeys.shortcut.display) {
                            if hotKeys.isRecording { hotKeys.finishRecording(with: nil) } else { hotKeys.startRecording() }
                        }
                        .frame(minWidth: 96)
                        Button("Reset") { hotKeys.resetToStandard() }
                            .disabled(hotKeys.isRecording || hotKeys.shortcut == .standard)
                    }
                }
                if !hotKeys.message.isEmpty {
                    Text(hotKeys.message).font(.caption).foregroundStyle(.secondary)
                }
                Toggle("Paste into the app you're using when you pick an item", isOn: $pasteAutomatically)
                Picker("Open the clipboard", selection: $placement) {
                    ForEach(ClipboardPopup.Placement.allCases, id: \.rawValue) { Text($0.label).tag($0.rawValue) }
                }
                Picker("Keep the last", selection: $historySize) {
                    ForEach([25, 50, 100, 200, 500], id: \.self) { Text("\($0) items").tag($0) }
                }
                Toggle("Add new screenshots and screen recordings", isOn: $addScreenCaptures)
                Text("macOS saves these as files, usually on the Desktop, instead of copying them. macOS may ask once if Clipboard Shelf can see that folder; no administrator is needed.")
                    .font(.caption).foregroundStyle(.secondary)
                Toggle("Pause clipboard history", isOn: $store.paused)
                LabeledContent("\(store.entries.count) items saved") {
                    Button("Clear History…") { confirmClear = true }
                }
                Text("Pinned items are always kept. Passwords copied from password managers are never saved.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Input sources") {
                Toggle("Press ⌘⇧ together and let go to switch input source", isOn: $hotKeys.switchesInput)
                Text("Switches to the next input source, for example U.S. ⇄ Pinyin. Holding ⌘⇧ with another key, like ⌘⇧4, doesn't switch.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if !trusted {
                Section("Paste in one click") {
                    Text("Right now, clicking an item copies it and you press ⌘V. To paste in one click, press Allow… and turn on Clipboard Shelf in Accessibility. On a work Mac, that needs an administrator. Everything else works without it.")
                        .font(.callout)
                    Button("Allow…") { ClipboardPopup.askForAccessibility() }
                }
            }
            Section("General") {
                Toggle("Open at login", isOn: Binding(get: { launchAtLogin }, set: { setLaunchAtLogin($0) }))
            }
        }
        .formStyle(.grouped)
        .frame(width: 470)
        .fixedSize(horizontal: false, vertical: true)
        .onReceive(tick) { _ in trusted = AXIsProcessTrusted() }
        .onChange(of: historySize) { store.applyHistorySize() }
        .confirmationDialog("Clear clipboard history?", isPresented: $confirmClear) {
            Button("Clear History", role: .destructive) { store.clearHistory() }
        } message: {
            Text("This deletes every item except pinned ones. It can't be undone.")
        }
    }

    private func setLaunchAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            NSSound.beep()
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}
```

### `build-app.sh`

```bash
#!/bin/bash
# Packages the program as "Clipboard Shelf.app", installs it in Applications, and reopens it
# Usage: run ./build-app.sh in the project folder
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP=".build/Clipboard Shelf.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/ClipboardShelf "$APP/Contents/MacOS/ClipboardShelf"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Clipboard Shelf</string>
    <key>CFBundleDisplayName</key>
    <string>Clipboard Shelf</string>
    <key>CFBundleIdentifier</key>
    <string>local.clipboardshelf</string>
    <key>CFBundleExecutable</key>
    <string>ClipboardShelf</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>3</string>
    <key>CFBundleShortVersionString</key>
    <string>0.3</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
PLIST

# Sign with this Mac's own "Clipboard Shelf Local Signing" certificate if make-signing-cert.sh has made one:
# then macOS keeps the Accessibility permission when the app is rebuilt. Otherwise sign ad hoc.
SIGN_NAME="Clipboard Shelf Local Signing"
SIGN_KEYCHAIN="$HOME/Library/Keychains/clipboard-shelf-signing.keychain-db"
SIGN_PASSWORD_FILE="$HOME/Library/Application Support/Clipboard Shelf/Signing/keychain-password"
if [ -f "$SIGN_KEYCHAIN" ] && [ -f "$SIGN_PASSWORD_FILE" ] \
    && security unlock-keychain -p "$(cat "$SIGN_PASSWORD_FILE")" "$SIGN_KEYCHAIN" 2>/dev/null \
    && codesign --force --sign "$SIGN_NAME" "$APP" 2>/dev/null; then
    echo "Signed with $SIGN_NAME"
else
    codesign --force --sign - "$APP"
    echo "Signed ad hoc. After each build, turn Clipboard Shelf off and on again in Accessibility (or run make-signing-cert.sh once)."
fi

# Quit the old version if it's running, install into Applications, and open it again.
# Without permission to write to /Applications, install into your own ~/Applications instead
DEST="/Applications"
if [ ! -w "$DEST" ]; then
    DEST="$HOME/Applications"
    mkdir -p "$DEST"
fi
pkill -x ClipboardShelf 2>/dev/null || true
# Earlier versions were called Clothesline and also hung screenshots on a line at the top of the screen.
# Quit and remove that app wherever it was installed, with its settings and permissions.
pkill -x Clothesline 2>/dev/null || true
rm -rf "/Applications/Clothesline.app" "$HOME/Applications/Clothesline.app" 2>/dev/null || true
defaults delete local.clothesline >/dev/null 2>&1 || true
tccutil reset All local.clothesline >/dev/null 2>&1 || true
rm -rf "$DEST/Clipboard Shelf.app"
cp -R "$APP" "$DEST/"
# Right after quitting, macOS sometimes refuses to open it; wait a moment and try again
sleep 1
open "$DEST/Clipboard Shelf.app" || { sleep 2; open "$DEST/Clipboard Shelf.app"; }
echo "Done. Installed $DEST/Clipboard Shelf.app and opened it."
```

### `make-signing-cert.sh`

```bash
#!/bin/bash
# Optional, run once per Mac: makes a "Clipboard Shelf Local Signing" certificate that build-app.sh signs with.
# Signed this way, macOS remembers the Accessibility permission when you rebuild the app.
# (Signed ad hoc, every build counts as a new app and the permission has to be given again.)
#
# The certificate only lives on this Mac, in its own small keychain. macOS asks for your login
# password once, to trust it for signing code. Nothing is sent anywhere.
# Usage: bash make-signing-cert.sh
set -euo pipefail

NAME="Clipboard Shelf Local Signing"
KEYCHAIN="$HOME/Library/Keychains/clipboard-shelf-signing.keychain-db"
DIR="$HOME/Library/Application Support/Clipboard Shelf/Signing"
PASSWORD_FILE="$DIR/keychain-password"

if [ -f "$KEYCHAIN" ] && [ -f "$PASSWORD_FILE" ] && security find-identity -v -p codesigning "$KEYCHAIN" | grep -q "$NAME" \
    && security list-keychains -d user | grep -q "clipboard-shelf-signing"; then
    echo "The signing certificate is already set up."
    exit 0
fi

if [ ! -f "$KEYCHAIN" ] || [ ! -f "$PASSWORD_FILE" ]; then
    rm -f "$KEYCHAIN"
    mkdir -p "$DIR"
    chmod 700 "$DIR"
    # A random password just for this keychain, kept where build-app.sh can read it
    /usr/bin/openssl rand -hex 16 | tr -d '\n' > "$PASSWORD_FILE"
    chmod 600 "$PASSWORD_FILE"
    PASSWORD=$(cat "$PASSWORD_FILE")
    security create-keychain -p "$PASSWORD" "$KEYCHAIN"
    security set-keychain-settings "$KEYCHAIN"     # never locks itself

    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    cat > "$TMP/cert.cnf" <<'CNF'
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = Clipboard Shelf Local Signing
[ext]
basicConstraints = critical, CA:false
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CNF
    /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config "$TMP/cert.cnf" \
        -keyout "$TMP/key.pem" -out "$TMP/cert.pem" 2>/dev/null
    /usr/bin/openssl pkcs12 -export -inkey "$TMP/key.pem" -in "$TMP/cert.pem" -name "$NAME" \
        -out "$TMP/identity.p12" -passout pass:"$PASSWORD"
    security import "$TMP/identity.p12" -k "$KEYCHAIN" -P "$PASSWORD" -T /usr/bin/codesign
    security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$PASSWORD" "$KEYCHAIN" >/dev/null
fi

PASSWORD=$(cat "$PASSWORD_FILE")
security unlock-keychain -p "$PASSWORD" "$KEYCHAIN"

# codesign only finds certificates in keychains on the search list, so add this one (keeping the others)
if ! security list-keychains -d user | grep -q "clipboard-shelf-signing"; then
    KEYCHAINS=()
    while IFS= read -r line; do
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line#\"}"
        line="${line%\"}"
        [ -n "$line" ] && KEYCHAINS+=("$line")
    done < <(security list-keychains -d user)
    security list-keychains -d user -s "${KEYCHAINS[@]}" "$KEYCHAIN"
fi
if ! security find-identity -v -p codesigning "$KEYCHAIN" | grep -q "$NAME"; then
    CERT=$(mktemp)
    security find-certificate -c "$NAME" -p "$KEYCHAIN" > "$CERT"
    echo "macOS will now ask for your login password, to trust this certificate for signing code only."
    security add-trusted-cert -r trustRoot -p codeSign -k "$KEYCHAIN" "$CERT"
    rm -f "$CERT"
fi
echo "Done. Run ./build-app.sh: from now on Accessibility stays on after rebuilding."
```

### `.gitignore`

```text
.build/
.swiftpm/
.DS_Store
```
