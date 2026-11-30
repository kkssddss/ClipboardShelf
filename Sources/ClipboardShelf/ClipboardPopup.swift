import AppKit
import Carbon.HIToolbox
import SwiftUI

// The clipboard popup: a small window like Windows' clipboard history (Win + V), opened with fn V.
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
