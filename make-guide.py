# Regenerates BUILD-GUIDE.md and the one-step installer install.sh. Run after changing code: python3 make-guide.py .
import sys, os
root = sys.argv[1]
files = [
    ("Package.swift", "swift"),
    ("Sources/ClipboardShelf/App.swift", "swift"),
    ("Sources/ClipboardShelf/ClipStore.swift", "swift"),
    ("Sources/ClipboardShelf/ClipboardPopup.swift", "swift"),
    ("Sources/ClipboardShelf/HotKey.swift", "swift"),
    ("Sources/ClipboardShelf/InputSwitcher.swift", "swift"),
    ("Sources/ClipboardShelf/SettingsView.swift", "swift"),
    ("Sources/ClipboardShelf/LineStore.swift", "swift"),
    ("Sources/ClipboardShelf/LineView.swift", "swift"),
    ("Sources/ClipboardShelf/Rope.swift", "swift"),
    ("Sources/ClipboardShelf/Animals.swift", "swift"),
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

This file has **all the source code and every step** you need to make Clipboard Shelf. Copy it to another Mac, follow the steps, and you'll build the exact same app on that Mac. You don't need to download any code from GitHub.

## What it does

**Clipboard history**

- Press **⌃V** (Control + V) and a small clipboard pops up next to your text cursor, like the clipboard history on Windows (Win + V). It shows the last 50 things you copied, newest at the top.
- It keeps every common format: plain text, rich text (RTF, HTML), links, pictures (PNG, JPEG, HEIC, GIF, TIFF, PDF), files from Finder, colors, and anything else an app puts on the clipboard.
- It's made of liquid glass, in the same style as GlassDock's Control Center: a stack of frosted glass tiles with a bright rim, white text, round glass buttons and pill buttons. On macOS 26 it uses Apple's own Liquid Glass; older macOS versions get frosted glass.
- **Click** an item (or pick it with ↑ ↓ and press ↩) to paste it into the app you're using. **⌘↩** only copies it. **⌘P** pins it, so it's kept forever. **⌫** deletes it. **Clear all** removes everything that isn't pinned.
- Passwords copied from password managers are never saved. Everything stays on your Mac.
- You can change the shortcut, the number of items and the paste behavior in **Settings**.

**Switching input sources with ⌘⇧**

- Press **⌘ and ⇧ together and let go** to switch to the next input source, for example U.S. ⇄ Pinyin, like Ctrl + Shift on Windows. Holding them with another key (⌘⇧4) or a click doesn't switch.
- macOS can't do this on its own, because its shortcuts always need another key. Chinese, Japanese and Korean input methods switch properly too (a known macOS bug is worked around).
- You can turn it off in Settings. If the 🌐 / fn key also switches input sources, set System Settings › Keyboard › "Press 🌐 key to" to **Do Nothing**.

**Screenshots at the top of the screen**

- A naturally sagging line across the top of the screen holds your **20 latest screenshots and screen recordings**, newest on the left.
- **Screenshots saved as files** are read from your screenshot folder (the Desktop by default).
- **Screenshots copied only to the clipboard and never saved** (for example with ⌃⇧⌘4, or from WeChat's screenshot tool) are saved automatically to a "Clipboard Shelf" folder in Pictures and hung on the line too.
- **Click** a picture to open it. **Pull it up and let go** to delete it: the file moves to the Trash, and the picture flips twice and blows away in the wind. **Drag it down** to drop the file into WeChat, Word, or any other app. Right-click for Open, Show in Finder, and Move to Trash.
- Two sheep, a pig, a cow, and a rooster walk back and forth on the line and stop to graze now and then. You can't click them.

**Menu bar**

- A 🧺 sits in the menu bar. **Click** it to show or hide the line of screenshots. **Long-press** (or right-click) it for Clipboard History, Settings, Open at Login and Quit.

## What you need

- A Mac running **macOS 14 or later**. Apple silicon and Intel both work: whichever Mac you build on, you get a version made for that Mac.
- **Xcode Command Line Tools**. In Terminal, run `xcode-select -p`. If it prints a path, they're already installed. If not, run `xcode-select --install`. Installing them needs an internet connection and may need an administrator password.
- Apart from that, you need **no internet connection** and no third-party libraries.
- On a work computer, first make sure your company allows running apps you build yourself, and turning on Accessibility for them (see below).

## The easy way: one file, one command

1. Get **`install.sh`** from the repo onto that Mac (download it from the GitHub page, or send it over by USB drive, email, or chat). For example, put it in your Downloads folder.
2. Open Terminal and run this (if the file isn't in Downloads, change the path to where it actually is):

```bash
bash ~/Downloads/install.sh
```

It writes all the source code to `~/code/ClipboardShelf`, then builds, installs, and opens the app. The first time takes about 1 minute.

If something goes wrong, copy the whole error from Terminal and paste it into a chatbot. It can usually tell you which step failed.

## The manual way (without install.sh)

**1. Make the folder** (run this in Terminal)

```bash
mkdir -p ~/code/ClipboardShelf/Sources/ClipboardShelf && cd ~/code/ClipboardShelf
```

**2. Create each file named in "Source code" below, and paste its contents in exactly as shown**

There are 14 files. Each path is relative to `~/code/ClipboardShelf`:

"""
for path, _ in files:
    head += f"- `{path}`\n"
head += """
**3. Build, install, and open it**

```bash
cd ~/code/ClipboardShelf && chmod +x build-app.sh && ./build-app.sh
```

The first build takes about 1 minute.

## After it's installed

- The app is installed in your Applications folder as **Clipboard Shelf** and opens by itself. Without administrator rights, it goes in your own `~/Applications` folder instead.
- **Turn on Accessibility.** The first time it opens, macOS asks whether Clipboard Shelf may control your computer. Click **Open System Settings** and turn on **Clipboard Shelf** under Privacy & Security › Accessibility. ⌘⇧ input switching and pasting for you only work after this. (The ⌃V shortcut works without it, but then picking an item only copies it.) 
- If a window asks whether the app can access your Desktop folder, click **Allow**. Otherwise it can't find your screenshots.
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
    f.write(head + body.rstrip("\n") + "\n")
print("written guide", len((head + body).splitlines()), "lines; install.sh", len(script.splitlines()), "lines")
