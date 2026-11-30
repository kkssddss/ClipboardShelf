// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClipboardShelf",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "ClipboardShelf")
    ]
)
