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
