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
