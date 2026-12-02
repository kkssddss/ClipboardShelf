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
