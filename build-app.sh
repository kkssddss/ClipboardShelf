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
    <string>3</string>
    <key>CFBundleShortVersionString</key>
    <string>0.3</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
PLIST

# Sign with this Mac's own "Clipboard Shelf Local Signing" certificate if make-signing-cert.sh has made one:
# then macOS keeps the Accessibility permission when the app is rebuilt. Otherwise sign ad hoc.
SIGN_NAME="Clipboard Shelf Local Signing"
SIGN_KEYCHAIN="$HOME/Library/Keychains/clipboard-shelf-signing.keychain-db"
SIGN_PASSWORD_FILE="$HOME/Library/Application Support/Clipboard Shelf/Signing/keychain-password"
if [ -f "$SIGN_KEYCHAIN" ] && [ -f "$SIGN_PASSWORD_FILE" ] \
    && security unlock-keychain -p "$(cat "$SIGN_PASSWORD_FILE")" "$SIGN_KEYCHAIN" 2>/dev/null \
    && codesign --force --sign "$SIGN_NAME" "$APP" 2>/dev/null; then
    echo "Signed with $SIGN_NAME"
else
    codesign --force --sign - "$APP"
    echo "Signed ad hoc. After each build, turn Clipboard Shelf off and on again in Accessibility (or run make-signing-cert.sh once)."
fi

# Quit the old version if it's running, install into Applications, and open it again.
# Without permission to write to /Applications, install into your own ~/Applications instead
DEST="/Applications"
if [ ! -w "$DEST" ]; then
    DEST="$HOME/Applications"
    mkdir -p "$DEST"
fi
pkill -x ClipboardShelf 2>/dev/null || true
# Earlier versions were called Clothesline and also hung screenshots on a line at the top of the screen.
# Quit and remove that app wherever it was installed, with its settings and permissions.
pkill -x Clothesline 2>/dev/null || true
rm -rf "/Applications/Clothesline.app" "$HOME/Applications/Clothesline.app" 2>/dev/null || true
defaults delete local.clothesline >/dev/null 2>&1 || true
tccutil reset All local.clothesline >/dev/null 2>&1 || true
rm -rf "$DEST/Clipboard Shelf.app"
cp -R "$APP" "$DEST/"
# Right after quitting, macOS sometimes refuses to open it; wait a moment and try again
sleep 1
open "$DEST/Clipboard Shelf.app" || { sleep 2; open "$DEST/Clipboard Shelf.app"; }
echo "Done. Installed $DEST/Clipboard Shelf.app and opened it."
