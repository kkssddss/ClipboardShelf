# Clipboard Shelf: Build It Yourself

This file has **all the source code and every step** you need to make Clipboard Shelf. Copy it to another Mac, follow the steps, and you'll build the exact same app on that Mac. You don't need to download any code from GitHub.

## What it does

**Clipboard history**

- Press **⌃V** (Control + V) and a small clipboard pops up next to your text cursor, like the clipboard history on Windows (Win + V). It shows the last 50 things you copied, newest at the top.
- It keeps every common format: plain text, rich text (RTF, HTML), links, pictures (PNG, JPEG, HEIC, GIF, TIFF, PDF), files from Finder, colors, and anything else an app puts on the clipboard.
- It's made of liquid glass, in the same style as GlassDock's Control Center: a stack of frosted glass tiles with a bright rim, white text, round glass buttons and pill buttons. On macOS 26 it uses Apple's own Liquid Glass; older macOS versions get frosted glass.
- **Click** an item (or pick it with ↑ ↓ and press ↩) to paste it into the app you're using. **⌘↩** only copies it. **⌘P** pins it, so it's kept forever. **⌫** deletes it. **Clear all** removes everything that isn't pinned.
- Passwords copied from password managers are never saved. Everything stays on your Mac.
- You can change the shortcut, the number of items and the paste behavior in **Settings**.

**Switching input sources with ⌘⇧**

- Press **⌘ and ⇧ together and let go** to switch to the next input source, for example U.S. ⇄ Pinyin, like Ctrl + Shift on Windows. Holding them with another key (⌘⇧4) or a click doesn't switch.
- macOS can't do this on its own, because its shortcuts always need another key. Chinese, Japanese and Korean input methods switch properly too (a known macOS bug is worked around).
- You can turn it off in Settings. If the 🌐 / fn key also switches input sources, set System Settings › Keyboard › "Press 🌐 key to" to **Do Nothing**.

**Screenshots at the top of the screen**

- A naturally sagging line across the top of the screen holds your **20 latest screenshots and screen recordings**, newest on the left.
- **Screenshots saved as files** are read from your screenshot folder (the Desktop by default).
- **Screenshots copied only to the clipboard and never saved** (for example with ⌃⇧⌘4, or from WeChat's screenshot tool) are saved automatically to a "Clipboard Shelf" folder in Pictures and hung on the line too.
- **Click** a picture to open it. **Pull it up and let go** to delete it: the file moves to the Trash, and the picture flips twice and blows away in the wind. **Drag it down** to drop the file into WeChat, Word, or any other app. Right-click for Open, Show in Finder, and Move to Trash.
- Two sheep, a pig, a cow, and a rooster walk back and forth on the line and stop to graze now and then. You can't click them.

**Menu bar**

- A 🧺 sits in the menu bar. **Click** it to show or hide the line of screenshots. **Long-press** (or right-click) it for Clipboard History, Settings, Open at Login and Quit.

## What you need

- A Mac running **macOS 14 or later**. Apple silicon and Intel both work: whichever Mac you build on, you get a version made for that Mac.
- **Xcode Command Line Tools**. In Terminal, run `xcode-select -p`. If it prints a path, they're already installed. If not, run `xcode-select --install`. Installing them needs an internet connection and may need an administrator password.
- Apart from that, you need **no internet connection** and no third-party libraries.
- On a work computer, first make sure your company allows running apps you build yourself, and turning on Accessibility for them (see below).

## The easy way: one file, one command

1. Get **`install.sh`** from the repo onto that Mac (download it from the GitHub page, or send it over by USB drive, email, or chat). For example, put it in your Downloads folder.
2. Open Terminal and run this (if the file isn't in Downloads, change the path to where it actually is):

```bash
bash ~/Downloads/install.sh
```

It writes all the source code to `~/code/ClipboardShelf`, then builds, installs, and opens the app. The first time takes about 1 minute.

If something goes wrong, copy the whole error from Terminal and paste it into a chatbot. It can usually tell you which step failed.

## The manual way (without install.sh)

**1. Make the folder** (run this in Terminal)

```bash
mkdir -p ~/code/ClipboardShelf/Sources/ClipboardShelf && cd ~/code/ClipboardShelf
```

**2. Create each file named in "Source code" below, and paste its contents in exactly as shown**

There are 14 files. Each path is relative to `~/code/ClipboardShelf`:

- `Package.swift`
- `Sources/ClipboardShelf/App.swift`
- `Sources/ClipboardShelf/ClipStore.swift`
- `Sources/ClipboardShelf/ClipboardPopup.swift`
- `Sources/ClipboardShelf/HotKey.swift`
- `Sources/ClipboardShelf/InputSwitcher.swift`
- `Sources/ClipboardShelf/SettingsView.swift`
- `Sources/ClipboardShelf/LineStore.swift`
- `Sources/ClipboardShelf/LineView.swift`
- `Sources/ClipboardShelf/Rope.swift`
- `Sources/ClipboardShelf/Animals.swift`
- `build-app.sh`
- `make-signing-cert.sh`
- `.gitignore`

**3. Build, install, and open it**

```bash
cd ~/code/ClipboardShelf && chmod +x build-app.sh && ./build-app.sh
```

The first build takes about 1 minute.

## After it's installed

- The app is installed in your Applications folder as **Clipboard Shelf** and opens by itself. Without administrator rights, it goes in your own `~/Applications` folder instead.
- **Turn on Accessibility.** The first time it opens, macOS asks whether Clipboard Shelf may control your computer. Click **Open System Settings** and turn on **Clipboard Shelf** under Privacy & Security › Accessibility. ⌘⇧ input switching and pasting for you only work after this. (The ⌃V shortcut works without it, but then picking an item only copies it.) 
- If a window asks whether the app can access your Desktop folder, click **Allow**. Otherwise it can't find your screenshots.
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
        UserDefaults.standard.register(defaults: ["historySize": 50, "pasteAutomatically": true, "commandShiftSwitchesInput": true])
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)   // no Dock icon
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var panel: NSPanel!
    private var statusItem: NSStatusItem!
    private let store = LineStore()
    private let clips = ClipStore()
    private let hotKeys = HotKeyCenter(shortcut: .load())
    private lazy var popup = ClipboardPopup(store: clips)
    private var settingsWindow: NSWindow?
    private let menu = NSMenu()
    private let historyItem = NSMenuItem(title: "Clipboard History", action: #selector(showClipboard), keyEquivalent: "")
    private let loginItem = NSMenuItem(title: "Open at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        makePanel()
        makeMenuBarButton()
        store.start()
        clips.start()
        popup.onOpenSettings = { [weak self] in self?.showSettings() }
        hotKeys.onPress = { [weak self] in self?.popup.toggle() }
        hotKeys.use(hotKeys.shortcut)
        // The first time: show Settings, so the shortcut and the permission it needs are easy to find
        if !UserDefaults.standard.bool(forKey: "welcomed") {
            UserDefaults.standard.set(true, forKey: "welcomed")
            showSettings()
        }
    }

    // A transparent, always-on-top window along the top of the screen. The line of screenshots is drawn inside it.
    // It starts at the very top of the screen (covering the menu bar) so pictures can fly all the way off the screen.
    private func makePanel() {
        guard let screen = NSScreen.main else { return }
        let area = screen.visibleFrame                          // the screen minus the menu bar and Dock
        let menuBarHeight = screen.frame.maxY - area.maxY
        let height: CGFloat = menuBarHeight + 240
        panel = NSPanel(
            contentRect: NSRect(x: area.minX, y: screen.frame.maxY - height, width: area.width, height: height),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false)
        panel.level = .statusBar                // above the menu bar, so flying pictures aren't hidden by it
        panel.isOpaque = false
        panel.backgroundColor = .clear          // transparent: clicks pass through empty areas (the menu bar still works)
        panel.hasShadow = false
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary]  // on every desktop

        let hosting = NSHostingView(rootView: LineView(store: store, topInset: menuBarHeight))
        hosting.sizingOptions = []              // don't let SwiftUI resize the window
        panel.contentView = hosting
        store.hostView = hosting                // needed to drag files into other apps
        panel.orderFrontRegardless()
    }

    // The 🧺 in the menu bar: click to show/hide, long-press (or right-click) for the menu
    private func makeMenuBarButton() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = statusItem.button else { return }
        button.title = "🧺"

        let press = PressView(frame: button.bounds)
        press.autoresizingMask = [.width, .height]
        press.onClick = { [weak self] in self?.toggle() }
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

    private func toggle() {
        if panel.isVisible { panel.orderOut(nil) } else { panel.orderFrontRegardless() }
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

// A transparent view over the 🧺 that tells a click from a long press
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

### `Sources/ClipboardShelf/ClipStore.swift`

```swift
import AppKit
import CryptoKit
import UniformTypeIdentifiers

// Clipboard history: everything you copy is saved here, in every format the app that copied it offered,
// so putting it back works exactly like the original copy.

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
        case .richText: "Rich text"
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
    private var fileCache: [UUID: [URL]] = [:]
    private var colorCache: [UUID: NSColor] = [:]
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
    static let coreTypes: Set<String> = [
        PasteType.plainText, PasteType.rtf, PasteType.rtfd, PasteType.html, PasteType.png, PasteType.jpeg,
        PasteType.heic, PasteType.gif, PasteType.pdf, PasteType.fileURL, PasteType.url, PasteType.urlName, PasteType.color,
    ]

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
        guard !items.isEmpty else { return nil }

        // Very big copies keep only the common formats
        if Self.total(items) > Self.maxEntryBytes {
            items = items.map { $0.filter { Self.coreTypes.contains($0.type) } }.filter { !$0.isEmpty }
            guard !items.isEmpty, Self.total(items) <= Self.maxEntryBytes else { return nil }
        }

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
        let items = formats(for: entry).filter { !$0.isEmpty }
        guard !items.isEmpty else { return }
        pasteboard.clearContents()
        let objects = items.enumerated().map { index, formats -> NSPasteboardItem in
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
            if index == 0 { item.setString(Self.ownBundleID, forType: NSPasteboard.PasteboardType(PasteType.source)) }
            return item
        }
        pasteboard.writeObjects(objects)
        moveToTop(entry.id)
    }

    private func moveToTop(_ id: UUID) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        var entry = entries.remove(at: index)
        entry.date = Date()
        entries.insert(entry, at: 0)
        saveIndex()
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
        guard let image = NSImage(contentsOf: directory(for: entry).appendingPathComponent("thumb.png")) else { return nil }
        thumbnails[entry.id] = image
        return image
    }

    func fileURLs(for entry: ClipEntry) -> [URL] {
        if let cached = fileCache[entry.id] { return cached }
        let urls = Self.fileURLs(in: formats(for: entry))
        fileCache[entry.id] = urls
        return urls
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
        fileCache[entry.id] = nil
        colorCache[entry.id] = nil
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
// It's made of liquid glass in the style of GlassDock's Control Center: a stack of frosted glass tiles
// with a bright rim lit from the top left, white text, round glass buttons and pill buttons.

final class PopupPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class PopupModel: ObservableObject {
    @Published var selectedID: UUID?
    @Published var hoveredID: UUID?
    @Published var openCount = 0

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
    static let size = NSSize(width: 412, height: 600)

    let store: ClipStore
    let model = PopupModel()
    var onOpenSettings: @MainActor () -> Void = {}
    private let panel: PopupPanel
    private var keyMonitor: Any?

    init(store: ClipStore) {
        self.store = store
        panel = PopupPanel(contentRect: NSRect(origin: .zero, size: Self.size),
                           styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        super.init()
        panel.level = .popUpMenu                 // above the line of screenshots at the top of the screen
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false                  // the board draws its own shadow
        panel.acceptsMouseMovedEvents = true
        panel.delegate = self
        panel.appearance = NSAppearance(named: .darkAqua)   // dark glass with white text, like GlassDock
        let board = ClipboardBoard(
            store: store, model: model,
            onChoose: { [weak self] entry, alternate in self?.choose(entry, alternate: alternate) },
            onSettings: { [weak self] in self?.openSettings() })
        let hosting = NSHostingView(rootView: board)
        hosting.frame = NSRect(origin: .zero, size: Self.size)
        hosting.sizingOptions = []
        panel.contentView = hosting
    }

    var isVisible: Bool { panel.isVisible }

    func toggle() {
        if isVisible { hide() } else { show() }
    }

    func show() {
        model.selectedID = nil
        model.hoveredID = nil
        model.openCount += 1
        panel.setFrameOrigin(origin())
        panel.makeKeyAndOrderFront(nil)
        if keyMonitor == nil {
            keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self, event.window === self.panel else { return event }
                self.handleKey(event)
                return nil
            }
        }
    }

    func hide() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        panel.orderOut(nil)
    }

    func windowDidResignKey(_ notification: Notification) {
        hide()
    }

    /// Opens next to the text cursor, like on Windows, or next to the mouse when there's no text cursor.
    private func origin() -> NSPoint {
        let size = Self.size
        let anchor = Caret.rect() ?? NSRect(origin: NSEvent.mouseLocation, size: .zero)
        let screen = NSScreen.screens.first { $0.frame.contains(anchor.origin) } ?? NSScreen.main ?? NSScreen.screens[0]
        let area = screen.visibleFrame
        var x = anchor.minX - 30
        var y = anchor.minY - size.height + 6        // just below the cursor
        if y < area.minY { y = anchor.maxY - 6 }     // no room below: just above it
        x = min(max(x, area.minX), area.maxX - size.width)
        y = min(max(y, area.minY), area.maxY - size.height)
        return NSPoint(x: x, y: y)
    }

    /// Puts the item back on the clipboard and, if that setting is on, pastes it into the app you're using.
    func choose(_ entry: ClipEntry, alternate: Bool) {
        let automatic = UserDefaults.standard.bool(forKey: "pasteAutomatically")
        let paste = alternate ? !automatic : automatic
        store.copy(entry)
        hide()
        guard paste, AXIsProcessTrusted() else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { Paster.pressCommandV() }
    }

    private func openSettings() {
        hide()
        onOpenSettings()
    }

    private func handleKey(_ event: NSEvent) {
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
            guard let entry = model.selection(in: entries) else { return }
            model.selectedID = entry.id
            model.move(by: 1, in: entries)              // select the next one
            if model.selectedID == entry.id { model.move(by: -1, in: entries) }
            store.delete(entry)
        default:
            guard command else { return }
            switch event.charactersIgnoringModifiers?.lowercased() {
            case "p": if let entry = model.selection(in: entries) { store.togglePin(entry) }
            case ",": openSettings()
            case "w": hide()
            default: break
            }
        }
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
        // Accessibility measures from the top of the main screen; windows are placed from the bottom
        let mainHeight = NSScreen.screens.first?.frame.height ?? 0
        let flipped = NSRect(x: rect.minX, y: mainHeight - rect.maxY, width: max(rect.width, 1), height: rect.height)
        return NSScreen.screens.contains { $0.frame.intersects(flipped) } ? flipped : nil
    }
}

// MARK: - The popup

struct ClipboardBoard: View {
    @ObservedObject var store: ClipStore
    @ObservedObject var model: PopupModel
    let onChoose: @MainActor (ClipEntry, Bool) -> Void
    let onSettings: @MainActor () -> Void
    @AppStorage("pasteAutomatically") private var pasteAutomatically = true
    @State private var settingsHovered = false

    var body: some View {
        let entries = store.entries
        let selected = model.selection(in: entries)?.id
        VStack(spacing: 12) {
            header
            if entries.isEmpty {
                emptyTile
                Spacer(minLength: 0)
            } else {
                list(entries, selected: selected)
            }
            settingsTile
        }
        .padding(16)
        .frame(width: ClipboardPopup.size.width, height: ClipboardPopup.size.height)
        .environment(\.colorScheme, .dark)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "list.clipboard").font(.system(size: 15, weight: .medium))
            Text("Clipboard").font(.system(size: 13.5, weight: .semibold))
            if store.paused {
                Text("Paused")
                    .font(.system(size: 11, weight: .semibold))
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(Capsule().fill(Ink.orange.opacity(0.85)))
            }
            Spacer()
            let canClear = store.entries.contains { !$0.pinned }
            Button("Clear all") { store.clearHistory() }
                .buttonStyle(PillButtonStyle())
                .disabled(!canClear)
                .opacity(canClear ? 1 : 0.45)
        }
        .foregroundStyle(Ink.primary)
        .textShadow()
        .padding(.leading, 18).padding(.trailing, 10)
        .frame(height: 48)
        .glassTile(radius: 24)
    }

    private func list(_ entries: [ClipEntry], selected: UUID?) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(entries) { entry in
                        ClipTile(store: store, entry: entry, selected: entry.id == selected,
                                 hovered: entry.id == model.hoveredID, pasteAutomatically: pasteAutomatically,
                                 onChoose: onChoose)
                            .id(entry.id)
                            .onHover { inside in
                                if inside {
                                    model.hoveredID = entry.id
                                } else if model.hoveredID == entry.id {
                                    model.hoveredID = nil
                                }
                            }
                            .onTapGesture { onChoose(entry, false) }
                    }
                }
            }
            .scrollIndicators(.never)
            .onChange(of: model.selectedID) { _, id in
                guard let id else { return }
                withAnimation(.easeOut(duration: 0.15)) { proxy.scrollTo(id) }
            }
            .onChange(of: model.openCount) {
                if let first = entries.first { proxy.scrollTo(first.id, anchor: .top) }
            }
        }
    }

    private var emptyTile: some View {
        VStack(spacing: 8) {
            Image(systemName: "doc.on.clipboard").font(.system(size: 26)).foregroundStyle(Ink.secondary)
            Text("Nothing copied yet").font(.system(size: 14, weight: .semibold)).foregroundStyle(Ink.primary)
            Text("Copy some text, a picture, a link or a file, and it shows up here.")
                .font(.system(size: 12)).foregroundStyle(Ink.secondary).multilineTextAlignment(.center)
        }
        .textShadow()
        .padding(.horizontal, 28).padding(.vertical, 30)
        .frame(maxWidth: .infinity)
        .glassTile()
    }

    /// Like "GlassDock settings" at the bottom of GlassDock's Control Center.
    private var settingsTile: some View {
        Button { onSettings() } label: {
            HStack(spacing: 10) {
                Image(systemName: "switch.2").font(.system(size: 15, weight: .medium))
                Text("Clipboard Shelf settings").font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(pasteAutomatically ? "↩ Paste   ⌘P Pin" : "↩ Copy   ⌘P Pin")
                    .font(.system(size: 11)).foregroundStyle(Ink.dim)
                    .lineLimit(1).fixedSize()
            }
            .foregroundStyle(Ink.primary)
            .textShadow()
            .padding(.horizontal, 18)
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .glassTile(radius: 22, wash: settingsHovered ? 0.12 : 0)
        .onHover { settingsHovered = $0 }
    }
}

// MARK: - One copied item

struct ClipTile: View {
    let store: ClipStore
    let entry: ClipEntry
    let selected: Bool
    let hovered: Bool
    let pasteAutomatically: Bool
    let onChoose: @MainActor (ClipEntry, Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Text(entry.kind.label).font(.system(size: 12, weight: .semibold)).foregroundStyle(Ink.secondary)
                if entry.pinned {
                    Image(systemName: "pin.fill").font(.system(size: 9, weight: .bold)).foregroundStyle(Ink.orange)
                }
            }
            content
            meta
        }
        .textShadow()
        .padding(.horizontal, 14).padding(.top, 12).padding(.bottom, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassTile(radius: 22, wash: selected ? 0.2 : hovered ? 0.12 : 0, rim: selected ? 1.7 : 1)
        .overlay(alignment: .topTrailing) {
            if hovered || selected { controls.padding(9) }
        }
        .animation(.easeOut(duration: 0.12), value: hovered)
        .contentShape(Rectangle())
        .contextMenu { menuItems }
    }

    @ViewBuilder private var content: some View {
        switch entry.kind {
        case .image:
            if let image = store.thumbnail(for: entry) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
                    .frame(maxWidth: .infinity, maxHeight: 150)
            } else {
                Text(entry.title).font(.system(size: 12.5)).foregroundStyle(Ink.primary)
            }
        case .file:
            HStack(spacing: 10) {
                if let url = store.fileURLs(for: entry).first {
                    Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable().frame(width: 34, height: 34)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Ink.primary).lineLimit(2)
                    Text(entry.detail).font(.system(size: 11)).foregroundStyle(Ink.secondary).lineLimit(1)
                }
            }
        case .color:
            HStack(spacing: 12) {
                Circle()
                    .fill(Color(nsColor: store.color(for: entry) ?? .gray))
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.55), lineWidth: 1.5))
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title).font(.system(size: 13, weight: .semibold, design: .monospaced)).foregroundStyle(Ink.primary)
                    Text(entry.detail).font(.system(size: 11)).foregroundStyle(Ink.secondary)
                }
            }
        case .link:
            HStack(spacing: 11) {
                GlassCircle(systemImage: "globe", size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.detail).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Ink.primary)
                    Text(entry.title).font(.system(size: 11.5)).foregroundStyle(Ink.secondary).lineLimit(2)
                }
            }
        case .other:
            HStack(spacing: 11) {
                GlassCircle(systemImage: "shippingbox", size: 34)
                Text(entry.title).font(.system(size: 12.5)).foregroundStyle(Ink.primary).lineLimit(2)
            }
        case .text, .richText:
            Text(entry.title)
                .font(.system(size: 12.5))
                .foregroundStyle(Ink.primary)
                .lineLimit(4)
                .lineSpacing(1.5)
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
        .foregroundStyle(Ink.secondary)
    }

    private var controls: some View {
        HStack(spacing: 6) {
            Button { store.togglePin(entry) } label: { Image(systemName: entry.pinned ? "pin.slash" : "pin") }
                .buttonStyle(RoundGlassButtonStyle())
                .help(entry.pinned ? "Unpin" : "Pin")
            Menu { menuItems } label: { Image(systemName: "ellipsis") }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .frame(width: 28, height: 28)
                .background(RoundGlassBackground(pressed: false))
                .help("More")
        }
    }

    @ViewBuilder private var menuItems: some View {
        Button(pasteAutomatically ? "Paste" : "Copy") { onChoose(entry, false) }
        Button(pasteAutomatically ? "Copy Only" : "Paste") { onChoose(entry, true) }
        Button(entry.pinned ? "Unpin" : "Pin") { store.togglePin(entry) }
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

// MARK: - Liquid glass (GlassDock's look)

/// GlassDock's text colors: white, with softer whites for labels, hints and fills.
enum Ink {
    static let primary = Color.white
    static let secondary = Color.white.opacity(0.72)
    static let dim = Color.white.opacity(0.42)
    static let fill = Color.white.opacity(0.16)
    static let hover = Color.white.opacity(0.26)
    static let orange = Color(red: 1, green: 0.62, blue: 0.04)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: opacity)
    }
}

@MainActor
enum GlassLook {
    /// For pictures of the popup made off screen, where real glass has nothing behind it to show.
    static var previewFill: Color?
}

extension View {
    /// A tile of frosted glass with a bright rim, lit from the top left.
    func glassTile(radius: CGFloat = 26, wash: Double = 0, rim: Double = 1) -> some View {
        modifier(GlassTile(radius: radius, wash: wash, rim: rim))
    }

    /// A faint shadow under white text, so it reads on any glass.
    func textShadow() -> some View {
        shadow(color: .black.opacity(0.3), radius: 1, x: 0, y: 0.5)
    }
}

struct GlassTile: ViewModifier {
    let radius: CGFloat
    let wash: Double          // white over the glass: hover and selection
    let rim: Double           // rim brightness

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let washed = content.background(shape.fill(Color.white.opacity(wash)))
        Group {
            if let fill = GlassLook.previewFill {
                washed.background(shape.fill(fill)).shadow(color: .black.opacity(0.18), radius: 12, y: 6)
            } else if #available(macOS 26.0, *) {
                washed.glassEffect(.regular, in: shape)
            } else {
                washed
                    .background(FrostedGlass().clipShape(shape))
                    .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
            }
        }
        .overlay(shape.strokeBorder(Self.rimGradient(rim), lineWidth: 1).allowsHitTesting(false))
    }

    /// A bright line on the side facing the light (top left), a weaker one on the far side.
    static func rimGradient(_ strength: Double) -> LinearGradient {
        LinearGradient(
            stops: [.init(color: .white.opacity(min(1, 0.62 * strength)), location: 0),
                    .init(color: .white.opacity(0.16 * strength), location: 0.4),
                    .init(color: .white.opacity(0.08 * strength), location: 0.7),
                    .init(color: .white.opacity(min(1, 0.3 * strength)), location: 1)],
            startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Frosted glass for Macs before macOS 26, which don't have Liquid Glass.
struct FrostedGlass: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

/// A round glass button, like GlassDock's mute buttons.
struct RoundGlassBackground: View {
    let pressed: Bool
    var body: some View {
        Circle()
            .fill(pressed ? Ink.hover : Ink.fill)
            .overlay(Circle().strokeBorder(Color.white.opacity(0.3), lineWidth: 1))
    }
}

struct RoundGlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11.5, weight: .semibold))
            .foregroundStyle(Ink.primary)
            .frame(width: 28, height: 28)
            .background(RoundGlassBackground(pressed: configuration.isPressed))
    }
}

struct GlassCircle: View {
    let systemImage: String
    let size: CGFloat
    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.45, weight: .medium))
            .foregroundStyle(Ink.primary)
            .frame(width: size, height: size)
            .background(RoundGlassBackground(pressed: false))
    }
}

/// A pill button, like GlassDock's device pickers.
struct PillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Ink.primary)
            .padding(.horizontal, 14)
            .frame(height: 28)
            .background(
                Capsule()
                    .fill(configuration.isPressed ? Ink.hover : Ink.fill)
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.28), lineWidth: 1)))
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
// The same event tap also switches the input source when you press ⌘⇧ together and let go.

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
    private var recorder: Any?
    private var askedForPermission = false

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
        // The key listener is needed for fn shortcuts and for switching input with ⌘⇧
        guard shortcut.usesFn || state.switchInput else {
            waitingForPermission = false
            return registered
        }
        if startTap() {
            waitingForPermission = false
            return registered
        }
        // No Accessibility permission yet: ask once, then keep trying quietly until it's given
        waitingForPermission = true
        if !askedForPermission {
            askedForPermission = true
            _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        }
        let timer = Timer(timeInterval: 1.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.startTap() else { return }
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
        let types: [CGEventType] = [.keyDown, .keyUp, .flagsChanged, .leftMouseDown, .rightMouseDown, .otherMouseDown]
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

    private func stop() {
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
    /// Presses ⌘V for you, so the chosen item lands in the app you were using. Needs Accessibility permission.
    static func pressCommandV() {
        let key = CGKeyCode(KeyboardLayout.keyCode(typing: "v") ?? UInt16(kVK_ANSI_V))
        let source = CGEventSource(stateID: .combinedSessionState)
        for isDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: isDown)
            event?.flags = .maskCommand
            event?.post(tap: .cgAnnotatedSessionEventTap)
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
                Picker("Keep the last", selection: $historySize) {
                    ForEach([25, 50, 100, 200, 500], id: \.self) { Text("\($0) items").tag($0) }
                }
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
                Section("Permission needed") {
                    Text("⌘⇧ input switching, pasting for you and shortcuts with fn need Accessibility permission. In System Settings, go to Privacy & Security › Accessibility and turn on Clipboard Shelf.")
                        .font(.callout)
                    Button("Open Accessibility Settings") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                            NSWorkspace.shared.open(url)
                        }
                    }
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

### `Sources/ClipboardShelf/LineStore.swift`

```swift
import AppKit
import SwiftUI
import QuickLookThumbnailing

// One screenshot or screen recording on the line
struct LineItem: Identifiable {
    let url: URL
    let date: Date
    let preview: NSImage?
    let fromClipboard: Bool     // a screenshot that was only on the clipboard, never saved as a file

    var id: String { url.path }
    var isVideo: Bool { ["mov", "mp4"].contains(url.pathExtension.lowercased()) }

    // Today's items show the time, older ones the date, always in English (e.g. "14:05", "Nov 22")
    var title: String {
        Calendar.current.isDateInToday(date)
            ? date.formatted(.dateTime.hour().minute().locale(Locale(identifier: "en_GB")))
            : date.formatted(.dateTime.month(.abbreviated).day().locale(Locale(identifier: "en_US")))
    }

    // A fixed number from the id, so each picture sways by a different amount and speed
    var seed: Int { id.unicodeScalars.reduce(0) { $0 &+ Int($1.value) } }
}

@MainActor
final class LineStore: ObservableObject {
    @Published var items: [LineItem] = []

    static let maxItems = 20
    private var thumbs: [URL: NSImage] = [:]                         // thumbnails, cached once made
    private var lastClipboardChange = NSPasteboard.general.changeCount

    // Clipboard-only screenshots are saved here (a "Clipboard Shelf" folder in Pictures)
    let clipboardFolder = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Pictures/Clipboard Shelf", isDirectory: true)

    func start() {
        Task {
            while true {
                saveClipboardScreenshot()
                await refresh()
                try? await Task.sleep(for: .seconds(1))   // check once a second
            }
        }
    }

    func refresh() async {
        // Don't refresh while a picture is flying away, so the animation isn't cut off
        guard leaving.isEmpty else { return }
        // Saved screenshots/recordings plus saved clipboard screenshots, sorted by time, newest 20
        var found: [URL: Date] = [:]
        for (url, date) in files(in: screenshotFolder(), onlyScreenshots: true) { found[url] = date }
        for (url, date) in files(in: clipboardFolder, onlyScreenshots: false) { found[url] = date }
        let latest = found.sorted { $0.value > $1.value }.prefix(Self.maxItems)

        var newItems: [LineItem] = []
        for (url, date) in latest {
            newItems.append(LineItem(
                url: url, date: date, preview: await thumbnail(for: url),
                fromClipboard: url.deletingLastPathComponent().path == clipboardFolder.path))
        }
        // Update only when something changed, so the view doesn't keep redrawing (and skip this round if a delete started while thumbnails were loading)
        guard leaving.isEmpty else { return }
        if newItems.map(\.id) != items.map(\.id) || newItems.map({ $0.preview == nil }) != items.map({ $0.preview == nil }) {
            items = newItems
        }
    }

    // MARK: Clipboard screenshots

    // When a screenshot only goes to the clipboard (e.g. ⌃⇧⌘4 or WeChat's screenshot tool), save it as a file so it can hang on the line too
    private func saveClipboardScreenshot() {
        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastClipboardChange else { return }
        lastClipboardChange = pasteboard.changeCount

        // Only plain images count: that's what a screenshot on the clipboard looks like.
        // Things copied from web pages or Finder come with a URL, file or text, so they don't count.
        // Pictures put back from the clipboard history aren't new screenshots either.
        let types = Set(pasteboard.types ?? [])
        let notScreenshot: [NSPasteboard.PasteboardType] = [.fileURL, .URL, .html, .string, .rtf]
        guard !ClipStore.isOwnRestore(pasteboard),
              types.contains(.png) || types.contains(.tiff),
              notScreenshot.allSatisfy({ !types.contains($0) }),
              let data = pngData(from: pasteboard) else { return }

        try? FileManager.default.createDirectory(at: clipboardFolder, withIntermediateDirectories: true)
        let name = "Clipboard Screenshot " + Self.nameFormatter.string(from: Date()) + ".png"
        try? data.write(to: clipboardFolder.appendingPathComponent(name))
    }

    private func pngData(from pasteboard: NSPasteboard) -> Data? {
        if let png = pasteboard.data(forType: .png) { return png }
        guard let tiff = pasteboard.data(forType: .tiff), let bitmap = NSBitmapImageRep(data: tiff) else { return nil }
        return bitmap.representation(using: .png, properties: [:])
    }

    private static let nameFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
        return formatter
    }()

    // MARK: Saved screenshots

    // Screenshots go to the Desktop by default; if you picked another location in the Screenshot app, use that
    private func screenshotFolder() -> URL {
        if let path = UserDefaults(suiteName: "com.apple.screencapture")?.string(forKey: "location") {
            return URL(fileURLWithPath: (path as NSString).expandingTildeInPath)
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop")
    }

    private func files(in folder: URL, onlyScreenshots: Bool) -> [(URL, Date)] {
        let types = ["png", "jpg", "jpeg", "heic", "mov", "mp4"]
        let all = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.creationDateKey], options: .skipsHiddenFiles)) ?? []

        return all.compactMap { url in
            guard types.contains(url.pathExtension.lowercased()) else { return nil }
            if onlyScreenshots, !Self.isScreenCapture(url) { return nil }
            let date = (try? url.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
            return (url, date)
        }
    }

    // macOS marks every screenshot with a hidden tag, whatever language the Mac uses.
    // Screen recordings may not have the tag, so also accept files whose names carry a date and time:
    // that's how macOS names screenshots and recordings in every language ("Screenshot 2026-11-23 at 14.05.09").
    private static func isScreenCapture(_ url: URL) -> Bool {
        if getxattr(url.path, "com.apple.metadata:kMDItemIsScreenCapture", nil, 0, 0, 0) > 0 { return true }
        let stamp = #"\d{4}-\d{2}-\d{2}.*\d{1,2}\.\d{2}\.\d{2}"#
        return url.lastPathComponent.range(of: stamp, options: .regularExpression) != nil
    }

    // Quick Look makes thumbnails for both pictures and videos
    private func thumbnail(for url: URL) async -> NSImage? {
        if let cached = thumbs[url] { return cached }
        let request = QLThumbnailGenerator.Request(
            fileAt: url, size: CGSize(width: 160, height: 100), scale: 2, representationTypes: .thumbnail)
        guard let rep = try? await QLThumbnailGenerator.shared.generateBestRepresentation(for: request) else { return nil }
        thumbs[url] = rep.nsImage
        return rep.nsImage
    }

    // MARK: Click and right-click menu

    func open(_ item: LineItem) {
        NSWorkspace.shared.open(item.url)
    }

    func revealInFinder(_ item: LineItem) {
        NSWorkspace.shared.activateFileViewerSelecting([item.url])
    }

    // Delete: move the file to the Trash (so it can be recovered), flip the picture twice and blow it away,
    // and take it off the line only after it's gone
    nonisolated static let deleteDuration = 2.6
    @Published private(set) var leaving: Set<String> = []     // pictures currently flying away

    func delete(_ item: LineItem) {
        guard !leaving.contains(item.id) else { return }
        try? FileManager.default.trashItem(at: item.url, resultingItemURL: nil)
        thumbs[item.url] = nil
        leaving.insert(item.id)
        Task {
            try? await Task.sleep(for: .seconds(Self.deleteDuration))
            items.removeAll { $0.id == item.id }
            leaving.remove(item.id)
        }
    }

    // MARK: Dragging files into other apps (WeChat, Word...)

    weak var hostView: NSView?                 // the view the line lives in, needed to start a drag
    private let dragSource = FileDragSource()

    // returns true if the drag started
    func beginFileDrag(_ item: LineItem) -> Bool {
        guard let view = hostView, let event = NSApp.currentEvent,
              event.type == .leftMouseDragged else { return false }
        let image = item.preview ?? NSWorkspace.shared.icon(forFile: item.url.path)
        let scale = min(1, 120 / max(image.size.width, image.size.height, 1))
        let size = NSSize(width: image.size.width * scale, height: image.size.height * scale)
        let point = view.convert(event.locationInWindow, from: nil)
        let dragItem = NSDraggingItem(pasteboardWriter: item.url as NSURL)
        dragItem.setDraggingFrame(NSRect(x: point.x - size.width / 2, y: point.y - size.height / 2,
                                         width: size.width, height: size.height), contents: image)
        view.beginDraggingSession(with: [dragItem], event: event, source: dragSource)
        return true
    }
}

@MainActor
final class FileDragSource: NSObject, NSDraggingSource {
    func draggingSession(_ session: NSDraggingSession,
                         sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        context == .outsideApplication ? .copy : []
    }
}
```

### `Sources/ClipboardShelf/LineView.swift`

```swift
import SwiftUI
import UniformTypeIdentifiers

struct LineView: View {
    @ObservedObject var store: LineStore
    var topInset: CGFloat = 0          // height taken by the menu bar at the top of the window

    var body: some View {
        GeometryReader { geo in
            let rope = Rope(width: geo.size.width, topY: topInset + 44)

            ZStack(alignment: .topLeading) {
                // The hanging screenshots and recordings; scrolls sideways when there are too many
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 22) {
                        ForEach(store.items) { item in
                            HangingCard(item: item)
                                .onTapGesture { store.open(item) }
                                .contextMenu {
                                    Button("Open") { store.open(item) }
                                    Button("Show in Finder") { store.revealInFinder(item) }
                                    Divider()
                                    Button("Move to Trash", role: .destructive) { store.delete(item) }
                                }
                                .modifier(PullUpToDelete(item: item, store: store,
                                                         leaving: store.leaving.contains(item.id)))
                                .modifier(Sway(seed: item.seed))
                                // Using its position on screen: tilt to match that part of the rope, then move down to the rope's height,
                                // so the picture's top edge sits right on the rope
                                .visualEffect { content, proxy in
                                    let x = proxy.frame(in: .global).midX
                                    return content
                                        .rotationEffect(.radians(rope.angle(at: x)), anchor: .top)
                                        .offset(y: rope.y(at: x) - rope.topY)
                                }
                                // New pictures fade in. A deleted one is already out of sight when its animation ends, so just remove it
                                .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.85, anchor: .top)),
                                                        removal: .identity))
                        }
                    }
                    .padding(.horizontal, 60)
                    .padding(.top, rope.topY - 2)          // picture tops sit on the rope (2 pt higher, so the rope covers the top edge)
                    .padding(.bottom, rope.sag + 12)
                }
                .scrollClipDisabled()                      // flying pictures can leave the scroll area

                // The rope (drawn in front of the pictures)
                RopeShape(rope: rope)
                    .stroke(Color(red: 0.66, green: 0.52, blue: 0.38),
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .overlay(
                        RopeShape(rope: rope)
                            .stroke(Color.white.opacity(0.35),
                                    style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [3, 4])))
                    .shadow(color: .black.opacity(0.25), radius: 1, y: 1)
                    .allowsHitTesting(false)

                // The animals
                AnimalsView(rope: rope)
            }
        }
        .animation(.spring(duration: 0.5), value: store.items.map(\.id))
    }
}

// Hold a picture to drag it anywhere; it follows the mouse:
//   pull it up more than 70 pt and let go → delete (flips twice, blows away)
//   let go before that → springs back onto the rope
//   drag it down → drop the file into another app (WeChat, Word...)
struct PullUpToDelete: ViewModifier {
    let item: LineItem
    let store: LineStore
    let leaving: Bool                           // flying away
    @State private var pull: CGSize = .zero
    @State private var flight = 0.0             // fly-away animation progress (0 to 1)
    @State private var draggingFile = false
    @GestureState private var pressing = false  // still held down (turns false by itself if the drag is interrupted)
    private let threshold: CGFloat = 70

    func body(content: Content) -> some View {
        let ready = pull.height < -threshold && !leaving
        content
            .overlay(alignment: .top) {
                if ready {
                    // Pulled far enough: a small trash can shows that letting go deletes it
                    Image(systemName: "trash.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(.red.opacity(0.85), in: Circle())
                        .offset(y: -12)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(ready ? 1.06 : 1)
            .animation(.spring(duration: 0.2), value: ready)      // animate only the trash can and the zoom, not the drag itself
            .offset(pull)                                          // follow the mouse
            .modifier(FloatAway(progress: flight))
            .gesture(
                DragGesture(minimumDistance: 3, coordinateSpace: .global)
                    .updating($pressing) { _, state, _ in state = true }
                    .onChanged { value in
                        guard !leaving, !draggingFile else { return }
                        let t = value.translation
                        // Clearly dragging down: drag the file out instead
                        if t.height > 28, t.height > abs(t.width), store.beginFileDrag(item) {
                            draggingFile = true
                            withAnimation(.spring(duration: 0.3)) { pull = .zero }
                            return
                        }
                        pull = CGSize(width: t.width, height: t.height > 0 ? t.height * 0.4 : t.height)
                    }
                    .onEnded { value in
                        guard !leaving, !draggingFile else { return }
                        if value.translation.height < -threshold {
                            store.delete(item)                     // fly away from where it was pulled to
                        } else {
                            springBack()
                        }
                    }
            )
            .allowsHitTesting(!leaving)
            .onChange(of: pressing) { _, isPressing in
                // Released (or the drag was interrupted): spring back unless it's flying away
                if !isPressing {
                    draggingFile = false
                    if !store.leaving.contains(item.id) && pull != .zero { springBack() }
                }
            }
            .onChange(of: leaving, initial: true) { _, isLeaving in
                if isLeaving && flight == 0 {
                    withAnimation(.linear(duration: LineStore.deleteDuration)) { flight = 1 }
                }
            }
    }

    private func springBack() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) { pull = .zero }
    }
}

// Delete animation: flips over twice, then a light wind carries it off, shrinking as it goes (kept small so it's easy on the eyes)
struct FloatAway: ViewModifier, Animatable {
    var progress: Double     // 0 = hanging, 1 = gone

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        let p = progress
        // First 45%: flip over twice (slow-fast-slow), shrinking while flipping, with almost no perspective so it never suddenly grows.
        // After the two flips it tips another 78° and lies flat, like a sheet of paper carried by the wind
        let a = min(p / 0.45, 1)
        let flip = a * a * (3 - 2 * a)
        // Last 55%: lying flat, it drifts up and to the right, smaller and fainter, bobbing slightly
        let b = max(0, (p - 0.45) / 0.55)
        let scale = (1 - 0.45 * flip) * (1 - 0.92 * pow(b, 0.9))
        let x = 90 * pow(b, 1.3) + sin(b * 2 * .pi) * 8
        let y = -10 * flip - 110 * b
        let tilt = (720 + 78) * flip + sin(b * 3 * .pi) * 6
        content
            .rotation3DEffect(.degrees(tilt), axis: (x: 1, y: 0, z: 0), perspective: 0.15)
            .rotationEffect(.degrees(sin(b * 2 * .pi) * 6))
            .scaleEffect(scale)
            .offset(x: x, y: y)
            .opacity(b < 0.65 ? 1 : 1 - (b - 0.65) / 0.35)
            .overlay {
                if p > 0 { WindStreaks(progress: p).offset(y: -30) }
            }
    }
}

// Wind: a few white streaks sweep from left to right, each curling at the end
struct WindStreaks: View {
    let progress: Double

    // Each streak: height, start, end (as fractions of the canvas), curl size, start time, line width
    private static let streaks: [(y: Double, from: Double, to: Double, curl: Double, delay: Double, width: Double)] = [
        (0.55, 0.05, 0.70, 9, 0.30, 1.4),
        (0.30, 0.15, 0.80, 7, 0.40, 1.2),
        (0.75, 0.10, 0.65, 0, 0.48, 1.0),
    ]

    var body: some View {
        Canvas { context, size in
            for streak in Self.streaks {
                let life = (progress - streak.delay) / 0.45          // each streak lasts 45% of the animation
                guard life > 0, life < 1 else { continue }
                let path = Self.path(streak, in: size).trimmedPath(from: max(0, life - 0.4), to: life)
                context.stroke(path, with: .color(.white.opacity(0.45 * sin(life * .pi))),
                               style: StrokeStyle(lineWidth: streak.width, lineCap: .round))
            }
        }
        .frame(width: 260, height: 170)
        .shadow(color: .black.opacity(0.15), radius: 1)     // faint, but still visible on light backgrounds
        .allowsHitTesting(false)
    }

    private static func path(_ s: (y: Double, from: Double, to: Double, curl: Double, delay: Double, width: Double),
                             in size: CGSize) -> Path {
        let y = s.y * size.height
        let x0 = s.from * size.width, x1 = s.to * size.width
        var path = Path()
        path.move(to: CGPoint(x: x0, y: y))
        // wavy line to the right
        path.addCurve(to: CGPoint(x: x1, y: y - 12),
                      control1: CGPoint(x: x0 + (x1 - x0) * 0.35, y: y - 16),
                      control2: CGPoint(x: x0 + (x1 - x0) * 0.65, y: y + 10))
        // small curl at the end
        if s.curl > 0 {
            path.addArc(center: CGPoint(x: x1, y: y - 12 - s.curl), radius: s.curl,
                        startAngle: .degrees(90), endAngle: .degrees(-200), clockwise: true)
        }
        return path
    }
}

// Gentle swaying; each picture swings by a different amount and speed
struct Sway: ViewModifier {
    let seed: Int
    @State private var swinging = false

    func body(content: Content) -> some View {
        let degrees = 1.2 + Double(seed % 5) * 0.4
        let duration = 1.6 + Double(seed % 7) * 0.15
        content
            .rotationEffect(.degrees(swinging ? degrees : -degrees), anchor: .top)
            .onAppear {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    swinging = true
                }
            }
    }
}

struct HangingCard: View {
    let item: LineItem

    var body: some View {
        VStack(spacing: 3) {
            picture

            Text(item.title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.8), radius: 1.5, y: 0.5)   // a shadow keeps it readable on the transparent background
                .lineLimit(1)
                .frame(maxWidth: 140)
        }
    }

    private func fitted(_ size: CGSize, maxWidth: CGFloat, maxHeight: CGFloat) -> CGSize {
        guard size.width > 0, size.height > 0 else { return CGSize(width: maxWidth, height: maxHeight) }
        let scale = min(maxWidth / size.width, maxHeight / size.height)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    // No frame, just the picture itself
    @ViewBuilder
    private var picture: some View {
        if let preview = item.preview {
            // Sized from the picture's own aspect ratio (max 140×88) so the frame matches the picture and its top edge is at the top
            let size = fitted(preview.size, maxWidth: 140, maxHeight: 88)
            Image(nsImage: preview)
                .resizable()
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay {
                    if item.isVideo {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.white, .black.opacity(0.4))
                    }
                }
                // Screenshots that were only on the clipboard get a small badge in the bottom-right corner
                .overlay(alignment: .bottomTrailing) {
                    if item.fromClipboard {
                        Image(systemName: "doc.on.clipboard.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.white)
                            .padding(4)
                            .background(.black.opacity(0.45), in: Circle())
                            .padding(4)
                    }
                }
                .shadow(color: .black.opacity(0.3), radius: 4, y: 3)
        } else {
            Image(systemName: item.isVideo ? "film" : "photo")
                .font(.system(size: 34))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.5), radius: 2)
                .frame(width: 88, height: 60)
        }
    }
}
```

### `Sources/ClipboardShelf/Rope.swift`

```swift
import SwiftUI

// The rope's shape: high at both ends, sagging in the middle
struct Rope: Sendable {
    var width: CGFloat
    var topY: CGFloat = 44      // height of the ends (leaves room above for the animals)
    var sag: CGFloat = 38       // how far the middle sags

    // rope height at x
    func y(at x: CGFloat) -> CGFloat {
        guard width > 0 else { return topY }
        let u = (x - width / 2) / (width / 2)          // -1 at the left end, 0 in the middle, 1 at the right end
        return topY + sag * (1 - u * u)
    }

    // rope angle at x (animals standing there tilt to match)
    func angle(at x: CGFloat) -> CGFloat {
        guard width > 0 else { return 0 }
        let half = width / 2
        return atan(-sag * 2 * (x - half) / (half * half))
    }
}

struct RopeShape: Shape {
    let rope: Rope

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rope.topY))
        // A control point at twice the sag draws exactly the y(at:) curve above
        path.addQuadCurve(to: CGPoint(x: rect.width, y: rope.topY),
                          control: CGPoint(x: rect.width / 2, y: rope.topY + rope.sag * 2))
        return path
    }
}
```

### `Sources/ClipboardShelf/Animals.swift`

```swift
import SwiftUI
import Observation

// Little animals walking back and forth on the rope.
// Drawn entirely in code with circles and ovals, on a 24×18 grid, facing right.
// Walking has two frames: the legs close and open, and the body lifts a little on the open frame.
// Now and then an animal stops to graze.

enum AnimalKind {
    case sheep, pig, cow, rooster
}

enum Pose {
    case walk0     // legs together
    case walk1     // legs apart (the body lifts a little)
    case nibble    // stopped, head down, grazing
}

// MARK: - The herd (moves every 70 ms)

@MainActor
@Observable
final class Herd {
    struct Member: Identifiable {
        let id: Int
        let kind: AnimalKind
        let scale: Double          // screen points per grid unit (the lamb is smaller)
        var x: Double
        var facing: Double         // 1 = facing right, -1 = facing left
        var nibble = 0             // ticks of grazing left
        var step = 0               // steps walked

        var pose: Pose { nibble > 0 ? .nibble : (step % 2 == 1 ? .walk1 : .walk0) }
        var bob: Double { pose == .walk1 ? -1 : 0 }
    }

    static let tick = 0.07                 // one tick = 70 ms
    static let stepTicks = 3               // switch legs every 3 ticks
    static let speed = 16.0                // grid units walked per second
    static let nibbleChance = 0.004        // 0.4% chance per tick of stopping to graze
    static let nibbleTicks = 18...36       // graze for 1.3 to 2.5 seconds

    var members: [Member] = []
    @ObservationIgnored var width: Double = 0
    @ObservationIgnored private var ticks = 0
    @ObservationIgnored private var timer: Timer?

    func start(width: Double) {
        self.width = width
        guard timer == nil else { return }
        // Two sheep (one is a lamb), a pig, a cow and a rooster
        let lineup: [(AnimalKind, Double)] = [(.sheep, 2.0), (.sheep, 1.5), (.pig, 2.0), (.cow, 2.1), (.rooster, 1.9)]
        members = lineup.shuffled().enumerated().map { index, animal in
            Member(id: index, kind: animal.0, scale: animal.1,
                   x: .random(in: 60...max(61, width - 60)), facing: Bool.random() ? 1 : -1)
        }
        let timer = Timer(timeInterval: Self.tick, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.step() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func step() {
        ticks += 1
        let left = 30.0, right = width - 30
        for i in members.indices {
            var m = members[i]
            if m.nibble > 0 {
                m.nibble -= 1
            } else {
                m.x += m.facing * Self.speed * m.scale * Self.tick
                if m.x >= right || m.x <= left {
                    // Reached the end: turn around and graze for a bit
                    m.x = min(max(m.x, left), right)
                    m.facing = -m.facing
                    m.nibble = Int.random(in: Self.nibbleTicks)
                } else if Double.random(in: 0..<1) < Self.nibbleChance {
                    m.nibble = Int.random(in: Self.nibbleTicks)
                }
                if ticks % Self.stepTicks == 0 { m.step += 1 }
            }
            members[i] = m
        }
    }
}

struct AnimalsView: View {
    let rope: Rope
    @State private var herd = Herd()

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(herd.members) { m in
                let x = CGFloat(m.x)
                let feet = (17.2 - 9) * m.scale        // distance from the canvas center to the feet
                AnimalSprite(kind: m.kind, pose: m.pose, scale: m.scale)
                    .scaleEffect(x: m.facing, y: 1)     // drawn facing right; mirrored when walking left
                    .rotationEffect(.radians(rope.angle(at: x)), anchor: UnitPoint(x: 0.5, y: 17.2 / 18))
                    .shadow(color: .black.opacity(0.3), radius: 1.2, y: 1)
                    .position(x: x, y: rope.y(at: x) - feet + 1 + m.bob)
                    .animation(.linear(duration: Herd.tick), value: m.x)   // glide smoothly between ticks
            }
        }
        .allowsHitTesting(false)                        // animals can't be clicked; clicks pass through
        .onAppear { herd.start(width: Double(rope.width)) }
        .onChange(of: rope.width) { _, width in herd.width = Double(width) }
    }
}

// MARK: - Drawing one animal

struct AnimalSprite: View {
    let kind: AnimalKind
    let pose: Pose
    let scale: Double

    var body: some View {
        Canvas { context, _ in
            AnimalPainter(u: CGFloat(scale), pose: pose).draw(kind, in: context)
        }
        .frame(width: 24 * scale, height: 18 * scale)
    }
}

// All coordinates are grid units (24×18, origin at top left, facing right), multiplied by u when drawn
struct AnimalPainter {
    let u: CGFloat
    let pose: Pose

    static let wool = hex(0xfbfaf4), woolEdge = hex(0xa7aab2), face = hex(0x4b4f59)
    static let blush = hex(0xff9fb0), pupil = hex(0x111111)

    // legs in (1), out (-1), or even while grazing (0)
    private var legShift: CGFloat {
        switch pose {
        case .walk0: return 1
        case .walk1: return -1
        case .nibble: return 0
        }
    }
    private var nibbling: Bool { pose == .nibble }

    func draw(_ kind: AnimalKind, in ctx: GraphicsContext) {
        switch kind {
        case .sheep: sheep(ctx)
        case .pig: pig(ctx)
        case .cow: cow(ctx)
        case .rooster: rooster(ctx)
        }
    }

    // MARK: Sheep

    private func sheep(_ ctx: GraphicsContext) {
        fourLegs(ctx, color: Self.face, width: 1.7, top: 11.5)
        let puffs: [(CGFloat, CGFloat)] = [(6.5, 7.2), (9.8, 5.6), (13.4, 5.8), (16.0, 7.6), (15.2, 10.6),
                                           (11.0, 11.4), (7.0, 10.6), (4.6, 9.0), (10.8, 8.4)]
        // Draw the 9 puffs slightly larger in gray, then cover them in wool color → only a gray outline is left
        for (cx, cy) in puffs { fill(ctx, oval(cx - 3.8, cy - 3.8, cx + 3.8, cy + 3.8), Self.woolEdge) }
        for (cx, cy) in puffs { fill(ctx, oval(cx - 3.3, cy - 3.3, cx + 3.3, cy + 3.3), Self.wool) }
        let headY: CGFloat = nibbling ? 9.4 : 5.4
        fill(ctx, oval(17.4, headY, 23.2, headY + 5.6), Self.face)              // head
        fill(ctx, oval(17.0, headY + 0.4, 19.2, headY + 2.0), Self.face)        // ear
        eye(ctx, 20.9, headY + 2.0)
        fill(ctx, oval(21.0, headY + 3.6, 22.4, headY + 4.4), Self.blush)       // blush
    }

    // MARK: Pig

    private func pig(_ ctx: GraphicsContext) {
        let pink = Self.hex(0xffc8d2), edge = Self.hex(0xe48ea3), leg = Self.hex(0xf4a9b8)
        let snout = Self.hex(0xf7a3b4), nostril = Self.hex(0xc0647a)
        fourLegs(ctx, color: leg, width: 1.9, top: 10.8)
        ctx.stroke(oval(1.9, 6.0, 3.9, 8.0), with: .color(edge), lineWidth: 0.55 * u)  // curly tail
        fill(ctx, oval(3.0, 4.0, 18.0, 13.7), edge)
        fill(ctx, oval(3.5, 4.5, 17.5, 13.2), pink)                              // body
        let headY: CGFloat = nibbling ? 7.6 : 4.4
        fill(ctx, triangle((16.4, headY + 1.4), (17.2, headY - 1.4), (18.6, headY + 0.8)), leg)  // back ear
        fill(ctx, oval(15.3, headY - 0.5, 22.7, headY + 6.5), edge)
        fill(ctx, oval(15.8, headY, 22.2, headY + 6.0), pink)                    // head
        fill(ctx, triangle((17.8, headY + 1.0), (19.0, headY - 1.6), (20.2, headY + 0.8)), leg)  // front ear
        fill(ctx, oval(20.9, headY + 2.2, 23.8, headY + 4.6), snout)             // snout
        fill(ctx, oval(21.6, headY + 3.0, 22.2, headY + 3.8), nostril)
        fill(ctx, oval(22.6, headY + 3.0, 23.2, headY + 3.8), nostril)
        eye(ctx, 19.4, headY + 2.0)
        fill(ctx, oval(17.8, headY + 3.8, 19.2, headY + 4.6), Self.blush)
    }

    // MARK: Cow

    private func cow(_ ctx: GraphicsContext) {
        let white = Self.wool, edge = Self.woolEdge, spot = Self.face
        let muzzle = Self.hex(0xffc9cf), nostril = Self.hex(0xc0647a), horn = Self.hex(0xf3e2b3)
        fourLegs(ctx, color: white, width: 1.8, top: 10.5, edge: edge, hoof: spot)
        var tail = Path()                                                        // tail
        tail.move(to: pt(3.4, 6.2))
        tail.addQuadCurve(to: pt(2.2, 10.6), control: pt(1.8, 7.0))
        ctx.stroke(tail, with: .color(spot), style: StrokeStyle(lineWidth: 0.5 * u, lineCap: .round))
        fill(ctx, oval(1.5, 10.0, 2.9, 11.9), spot)
        fill(ctx, rounded(2.5, 4.1, 18.1, 13.1, 3.7), edge)
        let torso = rounded(3.0, 4.6, 17.6, 12.6, 3.2)
        fill(ctx, torso, white)                                                  // body
        var spots = ctx                                                          // black spots
        spots.clip(to: torso)
        fill(spots, oval(4.8, 5.0, 9.4, 8.8), spot)
        fill(spots, oval(10.6, 8.6, 15.0, 13.0), spot)
        fill(spots, oval(14.2, 3.8, 17.8, 7.0), spot)
        let headY: CGFloat = nibbling ? 7.6 : 3.6
        fill(ctx, oval(17.6, headY - 1.3, 18.8, headY + 0.6), horn)              // little horn
        fill(ctx, oval(20.4, headY - 1.3, 21.6, headY + 0.6), horn)
        fill(ctx, oval(15.4, headY + 0.6, 18.2, headY + 2.4), edge)
        fill(ctx, oval(15.7, headY + 0.9, 17.9, headY + 2.1), white)             // ear
        fill(ctx, oval(16.3, headY - 0.5, 22.9, headY + 6.3), edge)
        let head = oval(16.8, headY, 22.4, headY + 5.8)
        fill(ctx, head, white)                                                   // head
        var patch = ctx
        patch.clip(to: head)
        fill(patch, oval(16.0, headY - 1.0, 20.2, headY + 2.8), spot)           // black patch around the eye
        fill(ctx, oval(19.4, headY + 3.1, 23.8, headY + 6.2), muzzle)            // pink muzzle
        fill(ctx, oval(20.6, headY + 4.2, 21.2, headY + 5.0), nostril)
        fill(ctx, oval(22.0, headY + 4.2, 22.6, headY + 5.0), nostril)
        eye(ctx, 19.9, headY + 2.0)
    }

    // MARK: Rooster

    private func rooster(_ ctx: GraphicsContext) {
        let body = Self.hex(0xd9774a), edge = Self.hex(0xa9502c), wing = Self.hex(0xb85c34)
        let neck = Self.hex(0xf0a45a), neckEdge = Self.hex(0xc9783a)
        let red = Self.hex(0xe63946), yellow = Self.hex(0xf2b134)
        let feathers = [Self.hex(0x1f3d45), Self.hex(0x2f5d62), Self.hex(0x3e7a6e)]
        // Two yellow legs that also open and close, with three toes each
        for (index, lx) in [9.4, 11.8].enumerated() {
            let x0 = CGFloat(lx) + (index == 0 ? legShift : -legShift) * 0.6
            fill(ctx, rounded(x0, 12.6, x0 + 0.9, 17.2, 0.45), yellow)
            fill(ctx, rounded(x0 - 0.5, 16.5, x0 + 2.2, 17.2, 0.35), yellow)
        }
        // Big raised tail (three dark green feathers)
        fill(ctx, oval(1.0, 3.6, 8.6, 6.0, rotation: -0.95, around: (5.6, 7.6)), feathers[0])
        fill(ctx, oval(0.8, 6.0, 8.0, 8.4, rotation: -0.55, around: (5.6, 8.6)), feathers[1])
        fill(ctx, oval(1.2, 8.6, 7.8, 10.8, rotation: -0.15, around: (5.8, 9.6)), feathers[2])
        // Body and wing
        fill(ctx, oval(5.3, 6.1, 16.5, 14.9), edge)
        fill(ctx, oval(5.8, 6.6, 16.0, 14.4), body)
        fill(ctx, oval(7.2, 9.0, 12.8, 12.6), wing)
        // Neck and head (lowered while grazing)
        let dy: CGFloat = nibbling ? 3.0 : 0
        fill(ctx, oval(12.5, 4.3 + dy, 18.1, 11.5), neckEdge)
        fill(ctx, oval(13.0, 4.8 + dy, 17.6, 11.0), neck)
        fill(ctx, oval(13.1, 2.5 + dy, 18.9, 8.1 + dy), neckEdge)
        fill(ctx, oval(13.6, 3.0 + dy, 18.4, 7.6 + dy), neck)
        // Red comb and wattle, yellow beak
        fill(ctx, oval(14.0, 1.6 + dy, 15.8, 3.4 + dy), red)
        fill(ctx, oval(15.1, 1.0 + dy, 17.1, 3.0 + dy), red)
        fill(ctx, oval(16.4, 1.6 + dy, 18.0, 3.4 + dy), red)
        fill(ctx, triangle((18.2, 4.6 + dy), (20.4, 5.5 + dy), (18.2, 6.4 + dy)), yellow)
        fill(ctx, oval(17.4, 6.0 + dy, 18.8, 8.4 + dy), red)
        eye(ctx, 16.7, 4.8 + dy)
    }

    // MARK: Drawing helpers

    // Four upright legs in two pairs: one pair moves in while the other moves out
    private func fourLegs(_ ctx: GraphicsContext, color: Color, width: CGFloat, top: CGFloat,
                          edge: Color? = nil, hoof: Color? = nil) {
        for (index, lx) in [6.0, 9.0, 13.5, 16.5].enumerated() {
            let x0 = CGFloat(lx) + (index % 2 == 0 ? legShift : -legShift) * 0.6
            if let edge { fill(ctx, rounded(x0 - 0.4, top, x0 + width + 0.4, 17.6, 1.0), edge) }
            fill(ctx, rounded(x0, top, x0 + width, 17.2, 0.8), color)
            if let hoof { fill(ctx, rounded(x0, 16.0, x0 + width, 17.2, 0.6), hoof) }
        }
    }

    // White of the eye plus a pupil set slightly down and right, looking ahead
    private func eye(_ ctx: GraphicsContext, _ x: CGFloat, _ y: CGFloat) {
        fill(ctx, oval(x - 0.9, y - 0.9, x + 0.9, y + 0.9), .white)
        fill(ctx, oval(x - 0.35, y - 0.35, x + 0.45, y + 0.45), Self.pupil)
    }

    private func fill(_ ctx: GraphicsContext, _ path: Path, _ color: Color) {
        ctx.fill(path, with: .color(color))
    }

    private func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * u, y: y * u) }

    // Oval from its top-left and bottom-right corners (like Pillow)
    private func oval(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x0 * u, y: y0 * u, width: (x1 - x0) * u, height: (y1 - y0) * u))
    }

    // Same, rotated around a point (for the rooster's tail feathers)
    private func oval(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat,
                      rotation: CGFloat, around p: (CGFloat, CGFloat)) -> Path {
        let c = pt(p.0, p.1)
        return oval(x0, y0, x1, y1).applying(
            CGAffineTransform(translationX: -c.x, y: -c.y)
                .concatenating(CGAffineTransform(rotationAngle: rotation))
                .concatenating(CGAffineTransform(translationX: c.x, y: c.y)))
    }

    private func rounded(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, _ r: CGFloat) -> Path {
        Path(roundedRect: CGRect(x: x0 * u, y: y0 * u, width: (x1 - x0) * u, height: (y1 - y0) * u),
             cornerRadius: r * u)
    }

    private func triangle(_ a: (CGFloat, CGFloat), _ b: (CGFloat, CGFloat), _ c: (CGFloat, CGFloat)) -> Path {
        var path = Path()
        path.move(to: pt(a.0, a.1))
        path.addLine(to: pt(b.0, b.1))
        path.addLine(to: pt(c.0, c.1))
        path.closeSubpath()
        return path
    }

    static func hex(_ value: UInt32) -> Color {
        Color(red: Double((value >> 16) & 0xff) / 255,
              green: Double((value >> 8) & 0xff) / 255,
              blue: Double(value & 0xff) / 255)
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
    <string>2</string>
    <key>CFBundleShortVersionString</key>
    <string>0.2</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSDesktopFolderUsageDescription</key>
    <string>Reads the screenshots and screen recordings on your Desktop to show them at the top of your screen.</string>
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
# Earlier versions of this app had another name; remove that copy too
pkill -x Clothesline 2>/dev/null || true
rm -rf "$DEST/Clothesline.app"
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
