# Clipboard Shelf

A small Mac menu-bar app that keeps the text, pictures and videos you copy, like the clipboard history on Windows (Win + V).
Press **⌃V** and it opens next to your text cursor. Click an item and it's pasted into the app you're typing in.

<p align="center"><img src="docs/images/popup.png" width="420" alt="The Clipboard Shelf popup: a soft gray card listing copied text, a picture and a link"></p>

## Features

- **Clipboard history.** The last 50 things you copied (25 to 500 in Settings), newest at the top.
- **Text, pictures and videos, without styling.** Text is always pasted as plain text, like "Clear All Formatting", so it matches wherever you paste it. Pictures are kept as pictures, and picture and video files from Finder (screenshots, screen recordings) as files. Other files, colors and app data are left out.
- **Screenshots and screen recordings show up too.** macOS saves them as files, usually on the Desktop, instead of copying them. Clipboard Shelf adds each new one to the history by itself, a recording with a frame of it as the preview. You can turn this off in Settings.
- **One click pastes.** Click an item, or choose it with ↑ ↓ and press ↩, and it's pasted into the text field you were in. ⌘↩ only copies it. Or drag it into any app, like a file into a chat.
- **Rename.** ⌘R, or Rename… in the … menu. Screenshots and recordings that are files on your Mac are renamed on disk too (the extension stays), and pasting them afterwards gives the renamed file. Things that only exist on the clipboard keep the name in the history.
- **Pin, delete, clear.** ⌘P pins an item so it's kept forever, ⌫ deletes it, and Clear all removes everything that isn't pinned.
- **Opens where you're working.** It opens next to the text cursor, on whichever screen you're using, Mac screen or external monitor. Settings can make it open at the mouse or in the middle of the screen instead.
- **Scrolls where you scroll.** While it's open, scrolling anywhere scrolls the clipboard, not the window behind it.
- **⌘⇧ switches input sources.** Press ⌘ and ⇧ together and let go to switch input source, for example U.S. ⇄ Pinyin, like Ctrl + Shift on Windows. Chinese, Japanese and Korean input methods switch properly too.
- **Soft, neumorphic look.** One light gray surface, raised cards, and the selected card pressed in.
- **Private.** Everything stays on your Mac. Passwords copied from password managers are never saved.

## Install

You need **macOS 14 or later** and the **Xcode Command Line Tools** (`xcode-select --install`). You don't need Xcode itself.

1. Download [`install.sh`](install.sh) and run it in Terminal:

   ```bash
   bash ~/Downloads/install.sh
   ```

   It writes the source code to `~/code/ClipboardShelf`, then builds, installs and opens **Clipboard Shelf**.

2. To paste in one click, press ⌃V, then **Allow** in the yellow notice, and turn on Clipboard Shelf under System Settings › Privacy & Security › Accessibility. That needs an administrator. Without it, drag items into your app, or click and press ⌘V; everything else, ⌘⇧ included, still works.

3. Optional: run `bash make-signing-cert.sh` once in `~/code/ClipboardShelf`, then `./build-app.sh`. Builds are then signed with a certificate that only lives on your Mac, so macOS keeps the Accessibility permission when you rebuild.

Can't download? [BUILD-GUIDE.md](BUILD-GUIDE.md) has every source file and step in one document. Copy it to the other Mac and follow it, or paste it into a chatbot there and have it build the app for you.

## Upgrading from the old version (Clothesline, with the line of screenshots)

Just install the new version the same way (download the new `install.sh` and run it). It quits the old app and removes it, with its settings and permissions. The line of screenshots, the animals and the 🧺 icon are gone; the menu bar now shows a clipboard icon.

A few things are left for you to decide:

- **Saved clipboard screenshots** stay in Pictures, in a folder named "Clipboard Shelf" (or "Clothesline"). Delete it if you don't need them.
- **The old source code folder** `~/code/Clothesline` (the new one is `~/code/ClipboardShelf`) can be deleted.
- **If "Open at login" was on**, turn it on again in Clipboard Shelf's Settings. If an old "Clothesline" item still shows under System Settings › General › Login Items, remove it there.

## Build from source

```bash
git clone https://github.com/kkssddss/ClipboardShelf.git
cd ClipboardShelf
./build-app.sh
```

`build-app.sh` builds a release version, installs it in Applications and opens it.

## Credits

Switching to Chinese, Japanese, Korean and Vietnamese input methods works around a macOS bug in the same way as [macism](https://github.com/laishulu/macism) by laishulu (MIT License).
