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
