import AppKit
import Carbon.HIToolbox
import SwiftUI

// The clipboard popup: a small window like Windows' clipboard history (Win + V), opened with fn V.
// It looks like a real clipboard: a hardboard with a metal clip, holding paper notes for text,
// photo prints for pictures, manila folders for files and paint chips for colors.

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
    static let size = NSSize(width: 380, height: 540)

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

// MARK: - The board

struct ClipboardBoard: View {
    @ObservedObject var store: ClipStore
    @ObservedObject var model: PopupModel
    let onChoose: @MainActor (ClipEntry, Bool) -> Void
    let onSettings: @MainActor () -> Void
    @AppStorage("pasteAutomatically") private var pasteAutomatically = true

    var body: some View {
        let entries = store.entries
        let selected = model.selection(in: entries)?.id
        ZStack(alignment: .top) {
            Hardboard()
                .padding(.top, 18).padding(.horizontal, 10).padding(.bottom, 20)
            VStack(spacing: 0) {
                header
                    .padding(.top, 66).padding(.horizontal, 28).padding(.bottom, 6)
                if entries.isEmpty {
                    StickyNote().padding(.top, 34)
                    Spacer(minLength: 0)
                } else {
                    list(entries, selected: selected)
                }
                footer
                    .padding(.horizontal, 28).padding(.top, 8).padding(.bottom, 34)
            }
            MetalClip().padding(.top, 2)
        }
        .frame(width: ClipboardPopup.size.width, height: ClipboardPopup.size.height)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text("Clipboard")
                .font(.system(size: 18, weight: .bold, design: .serif))
                .engraved()
            if store.paused {
                Text("Paused")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(Color(hex: 0xB3261E))
                    .padding(.horizontal, 5).padding(.vertical, 1)
                    .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color(hex: 0xB3261E), lineWidth: 1.2))
                    .rotationEffect(.degrees(-4))
            }
            Spacer()
            let canClear = store.entries.contains { !$0.pinned }
            Button("Clear all") { store.clearHistory() }
                .buttonStyle(PaperButtonStyle())
                .disabled(!canClear)
                .opacity(canClear ? 1 : 0.55)
            Button { onSettings() } label: { Image(systemName: "gearshape.fill") }
                .buttonStyle(MetalButtonStyle())
                .help("Settings")
        }
    }

    private func list(_ entries: [ClipEntry], selected: UUID?) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(entries) { entry in
                        ClipCard(store: store, entry: entry, selected: entry.id == selected,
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
                .padding(.horizontal, 28).padding(.vertical, 12)
            }
            .scrollIndicators(.never)
            .mask(
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.025),
                                       .init(color: .black, location: 0.975), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom))
            .onChange(of: model.selectedID) { _, id in
                guard let id else { return }
                withAnimation(.easeOut(duration: 0.15)) { proxy.scrollTo(id) }
            }
            .onChange(of: model.openCount) {
                if let first = entries.first { proxy.scrollTo(first.id, anchor: .top) }
            }
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            hint("↩", pasteAutomatically ? "Paste" : "Copy")
            hint("⌘↩", pasteAutomatically ? "Copy only" : "Paste")
            hint("⌘P", "Pin")
            hint("⌫", "Delete")
            Spacer(minLength: 0)
        }
        .font(.system(size: 10.5, weight: .semibold))
        .engraved()
    }

    private func hint(_ keys: String, _ label: String) -> some View {
        HStack(spacing: 3) {
            Text(keys).fontWeight(.heavy)
            Text(label)
        }
    }
}

// MARK: - One copied item

struct ClipCard: View {
    let store: ClipStore
    let entry: ClipEntry
    let selected: Bool
    let hovered: Bool
    let pasteAutomatically: Bool
    let onChoose: @MainActor (ClipEntry, Bool) -> Void

    static let ink = Color(hex: 0x2B2722)
    static let pencil = Color(hex: 0x7A7264)
    static let linkBlue = Color(hex: 0x1F5FBF)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
            meta
        }
        .padding(.horizontal, entry.kind == .image ? 8 : 12)
        .padding(.top, entry.kind == .image ? 8 : 11)
        .padding(.bottom, entry.kind == .image ? 7 : 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CardBackground(kind: entry.kind, lifted: hovered || selected))
        .overlay {
            if selected {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(Color(hex: 0x2F7CF6), lineWidth: 2.5)
                    .padding(-4)
            }
        }
        .overlay(alignment: .topLeading) {
            if entry.pinned { Pushpin().offset(x: -6, y: -8) }
        }
        .overlay(alignment: .topTrailing) {
            if hovered || selected { controls.padding(6) }
        }
        .offset(y: hovered ? -1 : 0)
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
                    .overlay(Rectangle().strokeBorder(Color.black.opacity(0.12), lineWidth: 0.5))
                    .frame(maxWidth: .infinity, maxHeight: 140)
            } else {
                Text(entry.title).foregroundStyle(Self.ink)
            }
        case .file:
            HStack(spacing: 10) {
                if let url = store.fileURLs(for: entry).first {
                    Image(nsImage: NSWorkspace.shared.icon(forFile: url.path))
                        .resizable().frame(width: 34, height: 34)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title).font(.system(size: 12.5, weight: .semibold)).lineLimit(2)
                    Text(entry.detail).font(.system(size: 10.5)).foregroundStyle(Self.pencil).lineLimit(1)
                }
            }
            .foregroundStyle(Self.ink)
        case .color:
            VStack(alignment: .leading, spacing: 7) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(nsColor: store.color(for: entry) ?? .gray))
                    .frame(height: 44)
                    .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(Color.black.opacity(0.12), lineWidth: 0.5))
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(entry.title).font(.system(size: 13, weight: .bold, design: .monospaced))
                    Text(entry.detail).font(.system(size: 10.5)).foregroundStyle(Self.pencil)
                }
                .foregroundStyle(Self.ink)
            }
        case .link:
            HStack(alignment: .top, spacing: 9) {
                Image(systemName: "globe").font(.system(size: 16)).foregroundStyle(Self.linkBlue)
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.detail).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Self.ink)
                    Text(entry.title).font(.system(size: 11.5)).underline().foregroundStyle(Self.linkBlue).lineLimit(2)
                }
            }
        case .other:
            HStack(spacing: 8) {
                Image(systemName: "shippingbox").font(.system(size: 15))
                Text(entry.title).font(.system(size: 12.5)).lineLimit(2)
            }
            .foregroundStyle(Self.ink)
        case .text, .richText:
            Text(entry.title)
                .font(.system(size: 12.5))
                .foregroundStyle(Self.ink)
                .lineLimit(4)
                .lineSpacing(1.5)
                .padding(.trailing, hovered || selected ? 50 : 0)
        }
    }

    private var meta: some View {
        HStack(spacing: 5) {
            if let icon = store.appIcon(entry.appBundleID) {
                Image(nsImage: icon).resizable().frame(width: 13, height: 13)
            }
            Text([entry.kind.label, entry.appName, timeAgo(entry.date)].compactMap { $0 }.joined(separator: " · "))
                .lineLimit(1)
        }
        .font(.system(size: 10.5))
        .foregroundStyle(Self.pencil)
        .padding(.horizontal, entry.kind == .image ? 3 : 0)
    }

    private var controls: some View {
        HStack(spacing: 5) {
            Button { store.togglePin(entry) } label: { Image(systemName: entry.pinned ? "pin.slash.fill" : "pin.fill") }
                .buttonStyle(MetalButtonStyle())
                .help(entry.pinned ? "Unpin" : "Pin")
            Menu { menuItems } label: { Image(systemName: "ellipsis") }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .frame(width: 22, height: 22)
                .background(MetalDisc())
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

// MARK: - Materials

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: opacity)
    }
}

extension View {
    /// Text pressed into the board: dark, with a light edge underneath.
    func engraved() -> some View {
        foregroundStyle(Color(hex: 0x3E2610, opacity: 0.85))
            .shadow(color: .white.opacity(0.35), radius: 0, x: 0, y: 1)
    }
}

/// Small repeatable random numbers, so textures look the same every time.
struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed &* 0x9E37_79B9_7F4A_7C15 | 1 }
    mutating func next() -> Double {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Double(state >> 11) / Double(1 << 53)
    }
}

/// The brown pressed-wood board of a clipboard.
struct Hardboard: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        shape
            .fill(LinearGradient(colors: [Color(hex: 0xC99F6E), Color(hex: 0xB4864F), Color(hex: 0xA4773F)],
                                 startPoint: .top, endPoint: .bottom))
            .overlay(Speckles(seed: 7, count: 2600, darkOpacity: 0.11, lightOpacity: 0.07, streaks: 90).clipShape(shape))
            .overlay(shape.fill(RadialGradient(colors: [.white.opacity(0.2), .clear], center: .topLeading,
                                               startRadius: 0, endRadius: 360)))
            .overlay(shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.45), .black.opacity(0.25)],
                                                       startPoint: .top, endPoint: .bottom), lineWidth: 1.5))
            .overlay(shape.stroke(Color(hex: 0x6B4520), lineWidth: 1))
            .shadow(color: .black.opacity(0.5), radius: 12, y: 8)
    }
}

/// Fine dots and grain lines for wood and paper.
struct Speckles: View {
    let seed: UInt64
    let count: Int
    let darkOpacity: Double
    let lightOpacity: Double
    var streaks = 0

    var body: some View {
        Canvas { context, size in
            var random = SeededRandom(seed: seed)
            for _ in 0..<streaks {
                let y = random.next() * size.height
                let x = random.next() * size.width
                var line = Path()
                line.move(to: CGPoint(x: x - 60, y: y))
                line.addLine(to: CGPoint(x: x + 60 + random.next() * 80, y: y + random.next() * 2 - 1))
                context.stroke(line, with: .color(.black.opacity(0.035)), lineWidth: 0.6)
            }
            for _ in 0..<count {
                let x = random.next() * size.width
                let y = random.next() * size.height
                let r = 0.4 + random.next() * 0.9
                let dark = random.next() < 0.6
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                             with: .color(dark ? .black.opacity(darkOpacity) : .white.opacity(lightOpacity)))
            }
        }
        .allowsHitTesting(false)
    }
}

/// The steel clip at the top of the board.
struct MetalClip: View {
    static let steel = LinearGradient(
        stops: [.init(color: Color(hex: 0xFDFDFE), location: 0), .init(color: Color(hex: 0xD7DBE1), location: 0.35),
                .init(color: Color(hex: 0xA0A7B1), location: 0.75), .init(color: Color(hex: 0xC9CED5), location: 1)],
        startPoint: .top, endPoint: .bottom)
    static let darkSteel = LinearGradient(
        stops: [.init(color: Color(hex: 0xF4F5F7), location: 0), .init(color: Color(hex: 0xBFC5CD), location: 0.45),
                .init(color: Color(hex: 0x8C939D), location: 1)],
        startPoint: .top, endPoint: .bottom)

    var body: some View {
        ZStack(alignment: .top) {
            // the plate riveted to the board
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Self.steel)
                .frame(width: 176, height: 32)
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Color(hex: 0x6E757E), lineWidth: 0.8))
                .overlay(alignment: .top) { Capsule().fill(.white.opacity(0.9)).frame(width: 156, height: 1).padding(.top, 2) }
                .overlay { HStack { Rivet(); Spacer(); Rivet() }.padding(.horizontal, 13) }
                .shadow(color: .black.opacity(0.45), radius: 2.5, y: 2.5)
                .padding(.top, 20)
            // the lever you press, with its finger hole
            ClipLever()
                .fill(Self.darkSteel, style: FillStyle(eoFill: true))
                .overlay(ClipLever().stroke(Color(hex: 0x5F666F), lineWidth: 0.8))
                .overlay(alignment: .top) {
                    Capsule().fill(.white.opacity(0.8)).frame(width: 60, height: 1).padding(.top, 1.5)
                }
                .frame(width: 116, height: 46)
                .shadow(color: .black.opacity(0.4), radius: 3, y: 3)
        }
        .frame(width: 180, height: 58, alignment: .top)
        .allowsHitTesting(false)
    }
}

struct ClipLever: Shape {
    func path(in r: CGRect) -> Path {
        var path = Path()
        let top: CGFloat = 14          // how much narrower the top is on each side
        path.move(to: CGPoint(x: r.minX + top + 8, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX - top - 8, y: r.minY))
        path.addQuadCurve(to: CGPoint(x: r.maxX - top, y: r.minY + 8), control: CGPoint(x: r.maxX - top, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX, y: r.maxY - 7))
        path.addQuadCurve(to: CGPoint(x: r.maxX - 7, y: r.maxY), control: CGPoint(x: r.maxX, y: r.maxY))
        path.addLine(to: CGPoint(x: r.minX + 7, y: r.maxY))
        path.addQuadCurve(to: CGPoint(x: r.minX, y: r.maxY - 7), control: CGPoint(x: r.minX, y: r.maxY))
        path.addLine(to: CGPoint(x: r.minX + top, y: r.minY + 8))
        path.addQuadCurve(to: CGPoint(x: r.minX + top + 8, y: r.minY), control: CGPoint(x: r.minX + top, y: r.minY))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: r.midX - 26, y: r.minY + 8, width: 52, height: 12),
                            cornerSize: CGSize(width: 6, height: 6))
        return path
    }
}

struct Rivet: View {
    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [.white, Color(hex: 0xA3AAB3), Color(hex: 0x5E646C)],
                                 center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0.3, endRadius: 5))
            .frame(width: 8, height: 8)
            .shadow(color: .black.opacity(0.35), radius: 0.5, y: 0.5)
    }
}

struct MetalDisc: View {
    var body: some View {
        Circle()
            .fill(MetalClip.steel)
            .overlay(Circle().strokeBorder(Color(hex: 0x7C838C), lineWidth: 0.6))
            .shadow(color: .black.opacity(0.3), radius: 1, y: 1)
    }
}

struct MetalButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(Color(hex: 0x3D434B))
            .frame(width: 22, height: 22)
            .background(MetalDisc())
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
    }
}

struct PaperButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11.5, weight: .semibold))
            .foregroundStyle(Color(hex: 0x3A3226))
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 3)
                    .fill(LinearGradient(colors: [Color(hex: 0xFFFEF8), Color(hex: 0xEDE6D3)], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .black.opacity(configuration.isPressed ? 0.15 : 0.35),
                            radius: configuration.isPressed ? 0.5 : 1.5, y: configuration.isPressed ? 0.5 : 1.5))
            .offset(y: configuration.isPressed ? 1 : 0)
    }
}

/// Paper for text and links, a glossy print for pictures, a manila folder for files.
struct CardBackground: View {
    let kind: ClipKind
    let lifted: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 2.5, style: .continuous)
        ZStack(alignment: .topLeading) {
            if kind == .file {
                // the folder's tab sticks out at the top
                UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4)
                    .fill(Color(hex: 0xF0D394))
                    .frame(width: 86, height: 14)
                    .offset(x: 10, y: -7)
            }
            shape
                .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                .overlay(Speckles(seed: kind == .file ? 3 : 11, count: 260, darkOpacity: 0.05, lightOpacity: 0.0).clipShape(shape))
                .overlay(shape.strokeBorder(Color.black.opacity(0.07), lineWidth: 0.5))
        }
        .shadow(color: .black.opacity(0.32), radius: lifted ? 2.5 : 1.2, y: lifted ? 2.5 : 1.2)
        .shadow(color: .black.opacity(lifted ? 0.28 : 0.16), radius: lifted ? 10 : 5, y: lifted ? 7 : 3)
    }

    private var colors: [Color] {
        switch kind {
        case .file: [Color(hex: 0xF6DEA6), Color(hex: 0xEAC985)]
        case .image: [Color.white, Color(hex: 0xF3F3F1)]
        default: [Color(hex: 0xFFFEF8), Color(hex: 0xF5F0E1)]
        }
    }
}

struct Pushpin: View {
    var body: some View {
        ZStack {
            Ellipse().fill(Color.black.opacity(0.3)).frame(width: 12, height: 6).offset(x: 4, y: 8).blur(radius: 1.5)
            Circle()
                .fill(RadialGradient(colors: [Color(hex: 0xFF8A80), Color(hex: 0xD32F2F), Color(hex: 0x8E1515)],
                                     center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0.5, endRadius: 9))
                .frame(width: 16, height: 16)
            Circle().fill(Color.white.opacity(0.75)).frame(width: 4, height: 4).offset(x: -3, y: -3)
        }
        .allowsHitTesting(false)
    }
}

/// Shown when nothing has been copied yet.
struct StickyNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Nothing copied yet").font(.custom("Noteworthy", size: 18).weight(.bold))
            Text("Copy some text, a picture, a link or a file, and it will show up here.")
                .font(.custom("Noteworthy", size: 14))
        }
        .foregroundStyle(Color(hex: 0x3B3320))
        .padding(16)
        .frame(width: 236, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(hex: 0xFFF59D), Color(hex: 0xFBE76A)], startPoint: .top, endPoint: .bottom)
                .shadow(color: .black.opacity(0.35), radius: 4, y: 3))
        .rotationEffect(.degrees(-2.5))
    }
}
