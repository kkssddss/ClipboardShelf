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
