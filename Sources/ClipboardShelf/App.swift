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
    private var statusItem: NSStatusItem!
    private let clips = ClipStore()
    private let hotKeys = HotKeyCenter(shortcut: .load())
    private lazy var popup = ClipboardPopup(store: clips, hotKeys: hotKeys)
    private var settingsWindow: NSWindow?
    private let menu = NSMenu()
    private let historyItem = NSMenuItem(title: "Clipboard History", action: #selector(showClipboard), keyEquivalent: "")
    private let loginItem = NSMenuItem(title: "Open at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        Log.write("started; allowed to paste (Accessibility): \(AXIsProcessTrusted())")
        makeMenuBarButton()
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
            // the same light gray as the cards, up into the title bar, in light and dark mode alike
            window.titlebarAppearsTransparent = true
            window.backgroundColor = NSColor(Neu.base)
            window.appearance = NSAppearance(named: .aqua)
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
