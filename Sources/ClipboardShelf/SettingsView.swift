import ServiceManagement
import SwiftUI

/// Settings, drawn in the same soft neumorphic style as the clipboard:
/// raised cards on one light gray, switches and choices pressed into them.
struct SettingsView: View {
    @ObservedObject var store: ClipStore
    @ObservedObject var hotKeys: HotKeyCenter
    @AppStorage("pasteAutomatically") private var pasteAutomatically = true
    @AppStorage("historySize") private var historySize = 50
    @AppStorage("popupPlacement") private var placement = ClipboardPopup.Placement.textCursor.rawValue
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var trusted = AXIsProcessTrusted()
    @State private var confirmClear = false
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !trusted { permissionCard }
            section("Clipboard history") {
                row("Shortcut") {
                    HStack(spacing: 10) {
                        Button(hotKeys.isRecording ? "Press keys…" : hotKeys.shortcut.display) {
                            if hotKeys.isRecording { hotKeys.finishRecording(with: nil) } else { hotKeys.startRecording() }
                        }
                        .buttonStyle(NeuPillButtonStyle(active: hotKeys.isRecording))
                        let canReset = !hotKeys.isRecording && hotKeys.shortcut != .standard
                        Button("Reset") { hotKeys.resetToStandard() }
                            .buttonStyle(NeuPillButtonStyle())
                            .disabled(!canReset)
                            .opacity(canReset ? 1 : 0.45)
                    }
                }
                if !hotKeys.message.isEmpty { note(hotKeys.message) }
                Groove()
                Toggle("Paste into the app you're using when you pick an item", isOn: $pasteAutomatically)
                Groove()
                VStack(alignment: .leading, spacing: 8) {
                    label("Open the clipboard")
                    ForEach(ClipboardPopup.Placement.allCases, id: \.rawValue) { option in
                        NeuRadio(title: option.label, selected: placement == option.rawValue) { placement = option.rawValue }
                    }
                }
                Groove()
                row("Keep the last") {
                    NeuSegmented(options: [25, 50, 100, 200, 500], selection: $historySize) { "\($0)" }
                }
                Groove()
                Toggle("Pause clipboard history", isOn: $store.paused)
                Groove()
                row("\(store.entries.count) items saved") {
                    Button("Clear History…") { confirmClear = true }.buttonStyle(NeuPillButtonStyle())
                }
                note("Pinned items are always kept. Passwords copied from password managers are never saved.")
            }
            section("Input sources") {
                Toggle("Press ⌘⇧ together and let go to switch input source", isOn: $hotKeys.switchesInput)
                note("Switches to the next input source, for example U.S. ⇄ Pinyin. Holding ⌘⇧ with another key, like ⌘⇧4, doesn't switch.")
            }
            section("General") {
                Toggle("Open at login", isOn: Binding(get: { launchAtLogin }, set: { setLaunchAtLogin($0) }))
            }
        }
        .toggleStyle(NeuToggleStyle())
        .padding(.horizontal, 26).padding(.top, 14).padding(.bottom, 28)
        .frame(width: 500)
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Neu.ink)
        .background(Neu.base)
        .environment(\.colorScheme, .light)
        .onReceive(tick) { _ in trusted = AXIsProcessTrusted() }
        .onChange(of: historySize) { store.applyHistorySize() }
        .confirmationDialog("Clear clipboard history?", isPresented: $confirmClear) {
            Button("Clear History", role: .destructive) { store.clearHistory() }
        } message: {
            Text("This deletes every item except pinned ones. It can't be undone.")
        }
    }

    /// A small heading over a raised card.
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 11.5, weight: .black, design: .rounded))
                .tracking(0.8)
                .padding(.leading, 6)
            VStack(alignment: .leading, spacing: 10) { content() }
                .padding(.horizontal, 18).padding(.vertical, 15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 24, style: .continuous).neuSurface(pressed: false, depth: 0.85))
        }
    }

    private func row<Control: View>(_ title: String, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: 12) {
            label(title)
            Spacer(minLength: 8)
            control()
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.system(size: 13, weight: .semibold, design: .rounded))
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundStyle(Neu.soft)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Shown at the top while macOS doesn't let the app paste for you (⌘⇧ works either way).
    private var permissionCard: some View {
        HStack(spacing: 12) {
            Circle().fill(Neu.accent).frame(width: 9, height: 9)
            VStack(alignment: .leading, spacing: 3) {
                Text("Clicking copies, then you press ⌘V").font(.system(size: 13, weight: .bold, design: .rounded))
                note("To paste in one click, press Allow and turn on Clipboard Shelf in Accessibility. On a work Mac, that needs an administrator. Everything else works without it.")
            }
            Spacer(minLength: 4)
            Button("Allow") { ClipboardPopup.askForAccessibility() }.buttonStyle(NeuPillButtonStyle())
        }
        .padding(.horizontal, 16).padding(.vertical, 11)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).neuPressed(depth: 0.8))
        .padding(.top, 6)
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

/// A switch: a track pressed into the card, with a raised knob. Yellow when it's on.
struct NeuToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 14) {
            configuration.label
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                if configuration.isOn {
                    Capsule().fill(Neu.accent
                        .shadow(.inner(color: .black.opacity(0.2), radius: 3, x: 2, y: 2))
                        .shadow(.inner(color: .white.opacity(0.45), radius: 3, x: -2, y: -2)))
                } else {
                    Capsule().neuPressed(depth: 0.65)
                }
                Circle()
                    .fill(Neu.base)
                    .shadow(color: Neu.shade.opacity(0.8), radius: 2.5, x: 1.5, y: 1.5)
                    .shadow(color: .white.opacity(0.9), radius: 2, x: -1, y: -1)
                    .frame(width: 22, height: 22)
                    .padding(3)
            }
            .frame(width: 50, height: 28)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { configuration.isOn.toggle() }
        }
        .accessibilityAddTraits(.isButton)
    }
}

/// One choice out of a few: a small well that gets a yellow dot when it's the chosen one.
struct NeuRadio: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().neuPressed(depth: 0.5)
                    if selected { Circle().fill(Neu.accent).frame(width: 10, height: 10) }
                }
                .frame(width: 22, height: 22)
                Text(title)
                    .font(.system(size: 13, weight: selected ? .bold : .medium, design: .rounded))
                    .foregroundStyle(selected ? Neu.ink : Neu.ink.opacity(0.8))
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.leading, 2)
    }
}

/// A row of options in one pressed-in track. The chosen one rises out of it.
struct NeuSegmented<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value
    let title: (Value) -> String

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.self) { option in
                let on = option == selection
                Button {
                    withAnimation(.easeOut(duration: 0.15)) { selection = option }
                } label: {
                    Text(title(option))
                        .font(.system(size: 12, weight: on ? .bold : .semibold, design: .rounded))
                        .foregroundStyle(on ? Neu.ink : Neu.soft)
                        .frame(minWidth: 36).padding(.horizontal, 4)
                        .frame(height: 26)
                        .background {
                            if on { Capsule().neuSurface(pressed: false, depth: 0.35) }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Capsule().neuPressed(depth: 0.6))
    }
}

/// A thin line cut into the card between settings.
struct Groove: View {
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Neu.shade.opacity(0.35)).frame(height: 1)
            Rectangle().fill(.white.opacity(0.9)).frame(height: 1)
        }
    }
}
