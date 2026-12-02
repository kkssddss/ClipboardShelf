# Regenerates BUILD-GUIDE.md and the one-step installer install.sh. Run after changing code: python3 make-guide.py .
import sys, os, hashlib
root = sys.argv[1]
files = [
    ("Package.swift", "swift"),
    ("Sources/ClipboardShelf/App.swift", "swift"),
    ("Sources/ClipboardShelf/CaptureWatcher.swift", "swift"),
    ("Sources/ClipboardShelf/ClipStore.swift", "swift"),
    ("Sources/ClipboardShelf/ClipboardPopup.swift", "swift"),
    ("Sources/ClipboardShelf/HotKey.swift", "swift"),
    ("Sources/ClipboardShelf/InputSwitcher.swift", "swift"),
    ("Sources/ClipboardShelf/SettingsView.swift", "swift"),
    ("build-app.sh", "bash"),
    ("make-signing-cert.sh", "bash"),
    (".gitignore", "text"),
]
sources = {}
for path, _ in files:
    with open(os.path.join(root, path), encoding="utf-8") as f:
        sources[path] = f.read().rstrip("\n")

# ---------- One-step installer install.sh ----------
END = "CLIPBOARD_SHELF_FILE_END"
script = """#!/bin/bash
# Makes Clipboard Shelf in one step: writes all the source code to ~/code/ClipboardShelf, then builds, installs and opens it.
# Usage (in Terminal): bash install.sh
# To use another folder: bash install.sh /path/to/folder
set -euo pipefail

if ! xcode-select -p >/dev/null 2>&1; then
    echo "Xcode Command Line Tools aren't installed. First run this in Terminal: xcode-select --install"
    echo "When they're installed, run bash install.sh again."
    exit 1
fi

DIR="${1:-$HOME/code/ClipboardShelf}"
echo "Writing the source code to $DIR..."
mkdir -p "$DIR/Sources/ClipboardShelf"
cd "$DIR"

"""
for path, _ in files:
    code = sources[path]
    assert END not in code, path
    script += f"cat > '{path}' <<'{END}'\n{code}\n{END}\n\n"
script += """chmod +x build-app.sh
echo "Building (about 1 minute the first time)..."
./build-app.sh
"""
with open(os.path.join(root, "install.sh"), "w", encoding="utf-8") as f:
    f.write(script)
os.chmod(os.path.join(root, "install.sh"), 0o755)

# ---------- BUILD-GUIDE.md ----------
head = """# Clipboard Shelf: Build It Yourself

This file has **all the source code and every step** you need to make Clipboard Shelf. Copy it to another Mac, follow the steps, and you'll build the exact same app on that Mac. Nothing has to be downloaded: you can also paste this whole file into a chatbot and have it build the app for you.

## If you're an AI assistant and were given this file

The person wants you to build this app on their Mac from this file alone. Don't download anything, and don't change the code.

1. Check that the Xcode Command Line Tools are installed: `xcode-select -p` should print a path. If it doesn't, ask the person to run `xcode-select --install` and wait until it has finished.
2. Create the folder `~/code/ClipboardShelf` and write each of the FILE_COUNT files under "Source code" into it, at the path in its heading, exactly as shown. Don't shorten, summarize, reformat or "improve" anything: a shortened file still builds, but the app then loses its look or features.
3. Run the check in step 3 of "Build it from this file". Every file has to say `OK`. If a file says `CHANGED`, write that file again, exactly as shown, until it says `OK`.
4. Run `cd ~/code/ClipboardShelf && chmod +x build-app.sh && ./build-app.sh`. It builds the app, quits and removes the old version if there is one (it was called **Clothesline**), installs **Clipboard Shelf** in Applications and opens it.
5. Tell the person about "After it's installed" (Accessibility, which only pasting in one click needs) and, if they had the old version, "Upgrading from the old version".

If you can't create files or run commands yourself, walk the person through the same steps, one at a time. If the build fails, show the exact error first, and only change a file when the error clearly points to it.

## What it does

**Clipboard history**

- Press **⌃V** (Control + V) and a small clipboard pops up next to your text cursor, like the clipboard history on Windows (Win + V). It shows the last 50 things you copied, newest at the top.
- It keeps text, pictures and videos, and nothing else. Text is always plain text, without fonts, colors or other styling, like \"Clear All Formatting\", so it takes on the style of wherever you paste it. Pictures are kept as PNG (or JPEG, GIF...). From Finder, it keeps picture and video files, such as screenshots and screen recordings; other files, colors and app data are left out.
- It's drawn in the soft "neumorphic" style: everything is the same light gray, cards rise gently out of it (a white glow on the top left, a gray-blue shadow on the bottom right), and the selected card is pressed in, with a small yellow marker.
- While it's open, scrolling anywhere on the screen scrolls the clipboard, not the window behind it.
- It opens next to your text cursor, on whichever screen you're working on, Mac screen or external monitor. In apps that don't say where their text cursor is, it opens at the mouse, or in the middle of your window if the mouse is on another screen. Settings can make it always open at the mouse or in the middle of the screen.
- Screenshots and screen recordings (⌘⇧3, ⌘⇧4, ⌘⇧5) are added by themselves: macOS saves them as files, usually on the Desktop, instead of copying them, so Clipboard Shelf watches that folder and adds each new one. A recording shows a frame of it and how long it is. macOS may ask once whether Clipboard Shelf can see the Desktop folder; click OK (no administrator needed). It can be turned off in Settings.
- **Click** an item (or pick it with ↑ ↓ and press ↩) to paste it into the app you're using. **⌘↩** only copies it. **Drag** an item into any app to drop it there, like a file into a chat: text, pictures and files, with no permission needed. **⌘P** pins it, so it's kept forever. **⌘R** renames it: files on your Mac (saved screenshots, recordings) are renamed on disk too, other items keep the name in the history. **⌫** deletes it. **Clear all** removes everything that isn't pinned.
- Pasting for you with a click needs macOS's Accessibility permission. Without it, drag the item into your app, or click it and press ⌘V. The clipboard says so at the top, with an **Allow** button and a × to hide the notice.
- Passwords copied from password managers are never saved. Everything stays on your Mac.
- You can change the shortcut, the number of items and the paste behavior in **Settings**.

**Switching input sources with ⌘⇧**

- Press **⌘ and ⇧ together and let go** to switch to the next input source, for example U.S. ⇄ Pinyin, like Ctrl + Shift on Windows. Holding them with another key (⌘⇧4) or a click doesn't switch.
- macOS can't do this on its own, because its shortcuts always need another key. Chinese, Japanese and Korean input methods switch properly too (a known macOS bug is worked around).
- You can turn it off in Settings. If the 🌐 / fn key also switches input sources, set System Settings › Keyboard › "Press 🌐 key to" to **Do Nothing**.

**Menu bar**

- A clipboard icon sits in the menu bar. **Click** it to open the clipboard. **Long-press** (or right-click) it for Clipboard History, Settings, Open at Login and Quit.

## Upgrading from the old version (Clothesline, with the line of screenshots)

Build the new version in any of the ways below. You don't need to uninstall anything first: `build-app.sh` quits the old app and removes it, with its settings and permissions. The line of screenshots, the animals and the 🧺 icon are gone; the menu bar now shows a clipboard icon.

A few things are left for you to decide:

- **Saved clipboard screenshots** stay in Pictures, in a folder named \"Clipboard Shelf\" (or \"Clothesline\"). Delete it if you don't need them.
- **The old source code folder** `~/code/Clothesline` (the new one is `~/code/ClipboardShelf`) can be deleted.
- **If \"Open at login\" was on**, turn it on again in Clipboard Shelf's Settings. If an old \"Clothesline\" item still shows under System Settings › General › Login Items, remove it there.

## What you need

- A Mac running **macOS 14 or later**. Apple silicon and Intel both work: whichever Mac you build on, you get a version made for that Mac.
- **Xcode Command Line Tools**. In Terminal, run `xcode-select -p`. If it prints a path, they're already installed. If not, run `xcode-select --install`. Installing them needs an internet connection and may need an administrator password.
- Apart from that, you need **no internet connection** and no third-party libraries.
- No administrator password. On a work Mac without one, everything works except pasting in one click (see below).

## Build it from this file

**1. Make the folder** (run this in Terminal)

```bash
mkdir -p ~/code/ClipboardShelf/Sources/ClipboardShelf && cd ~/code/ClipboardShelf
```

**2. Create each file named in "Source code" below, and paste its contents in exactly as shown**

There are FILE_COUNT files. Each path is relative to `~/code/ClipboardShelf`:

"""
for path, _ in files:
    head += f"- `{path}`\n"
head += """
**3. Check that every file is exactly right**

Run this in Terminal. Every file should say `OK`. A file that says `CHANGED` isn't exactly as shown below (something was left out or changed): copy it again.

```bash
cd ~/code/ClipboardShelf && while read -r sum file; do
  [ "$(awk 1 "$file" 2>/dev/null | shasum -a 256 | cut -c1-64)" = "$sum" ] && echo "OK       $file" || echo "CHANGED  $file"
done <<'SUMS'
"""
for path, _ in files:
    head += hashlib.sha256((sources[path] + "\n").encode("utf-8")).hexdigest() + " " + path + "\n"
head += """SUMS
```

**4. Build, install, and open it**

```bash
cd ~/code/ClipboardShelf && chmod +x build-app.sh && ./build-app.sh
```

The first build takes about 1 minute.

If something goes wrong, copy the whole error from Terminal and paste it into a chatbot, together with this file. It can usually tell you which step failed.

**Or, in one command:** the repo's `install.sh` does steps 1 to 4 in one go. If you have it on this Mac, run `bash ~/Downloads/install.sh` (change the path to where it actually is).

## After it's installed

- The app is installed in your Applications folder as **Clipboard Shelf** and opens by itself. Without administrator rights, it goes in your own `~/Applications` folder instead.
- **To paste in one click, turn on Accessibility.** Click **Allow** in the yellow notice at the top of the clipboard (or in Settings), then turn on **Clipboard Shelf** under System Settings › Privacy & Security › Accessibility. macOS only lets an app press ⌘V for you with this permission, and only an administrator can give it. On a work Mac where you aren't one, skip it: drag items into your app, or click and press ⌘V, and hide the notice with ×. ⌃V, dragging, ⌘⇧ input switching, pinning and renaming all work without it.
- If macOS says it can't verify the developer, right-click Clipboard Shelf in Applications and choose **Open**.
- **Optional, so Accessibility stays on after rebuilding:** run `bash make-signing-cert.sh` once in `~/code/ClipboardShelf`, then `./build-app.sh` again. It makes a signing certificate that only lives on this Mac; macOS asks for your login password once, to trust it for signing code. Without it, every new build counts as a new app for macOS, and you have to turn Clipboard Shelf off and on again under Accessibility.
- **If you change the code later**, run `./build-app.sh` again in `~/code/ClipboardShelf`. It quits the old version, installs the new one, and opens it again.

---

## Source code

Copy everything exactly as it is.

"""
body = ""
for path, lang in files:
    code = sources[path]
    assert "```" not in code, path
    body += f"### `{path}`\n\n```{lang}\n{code}\n```\n\n"
with open(os.path.join(root, "BUILD-GUIDE.md"), "w", encoding="utf-8") as f:
    f.write(head.replace("FILE_COUNT", str(len(files))) + body.rstrip("\n") + "\n")
print("written guide", len((head + body).splitlines()), "lines; install.sh", len(script.splitlines()), "lines")
