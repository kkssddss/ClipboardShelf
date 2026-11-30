#!/bin/bash
# Packages the program as "Clipboard Shelf.app", installs it in Applications, and reopens it
# Usage: run ./build-app.sh in the project folder
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP=".build/Clipboard Shelf.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/ClipboardShelf "$APP/Contents/MacOS/ClipboardShelf"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Clipboard Shelf</string>
    <key>CFBundleDisplayName</key>
    <string>Clipboard Shelf</string>
    <key>CFBundleIdentifier</key>
    <string>local.clipboardshelf</string>
    <key>CFBundleExecutable</key>
    <string>ClipboardShelf</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>CFBundleShortVersionString</key>
    <string>0.2</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSDesktopFolderUsageDescription</key>
    <string>Reads the screenshots and screen recordings on your Desktop to show them at the top of your screen.</string>
</dict>
</plist>
PLIST

codesign --force --sign - "$APP"

# Quit the old version if it's running, install into Applications, and open it again.
# Without permission to write to /Applications, install into your own ~/Applications instead
DEST="/Applications"
if [ ! -w "$DEST" ]; then
    DEST="$HOME/Applications"
    mkdir -p "$DEST"
fi
pkill -x ClipboardShelf 2>/dev/null || true
# Earlier versions of this app had another name; remove that copy too
pkill -x Clothesline 2>/dev/null || true
rm -rf "$DEST/Clothesline.app"
rm -rf "$DEST/Clipboard Shelf.app"
cp -R "$APP" "$DEST/"
# Right after quitting, macOS sometimes refuses to open it; wait a moment and try again
sleep 1
open "$DEST/Clipboard Shelf.app" || { sleep 2; open "$DEST/Clipboard Shelf.app"; }
echo "Done. Installed $DEST/Clipboard Shelf.app and opened it."
