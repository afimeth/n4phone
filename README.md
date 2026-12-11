# n4phone

Small shell scripts that drive an Android phone and a remote desktop browser
from the command line. Status: **proof of concept**.

## What it demonstrates

- `ui.sh` - tap Android UI elements by their text / content-desc (via
  `uiautomator dump`) instead of fixed coordinates; type Unicode text through
  ADBKeyboard; record a short screen GIF.
- `bookmarks.sh` - open the X (Twitter) bookmarks page on the phone, scroll,
  scrape post text from the UI tree and print only lines not seen before.
- `notifs.sh` - read the last N phone notifications from a JSONL log kept by a
  watcher on an always-on node.
- `gemini.sh` - send a question to a signed-in Gemini tab in Firefox on a
  remote Hyprland desktop (ydotool + clipboard), and wait for the answer to
  stabilise before printing it.
- `gemdl.sh` / `gembatch.sh` - batch Gemini video generation on that desktop
  (via a `hagent` click/type helper), download each result, copy it back with
  `scp` and make a contact sheet with ffmpeg.

## How it works

Everything is plain `adb`, `ssh`, `uiautomator`, `ydotool`, `wl-copy/wl-paste`
and `ffmpeg`. Remote hosts are ssh aliases; the phone is addressed by its adb
serial. The desktop scripts use screen coordinates from one particular display
layout, so treat them as examples to adapt.

## Running

```sh
cp .env.example .env      # set ANDROID_SERIAL, GPU_HOST, WATCH_HOST, ...
./ui.sh tapel 'Settings'  # tap the first element labelled "Settings"
./ui.sh gif 10            # 10-frame GIF of the phone screen
./bookmarks.sh 8          # scroll 8 times, print new bookmark text
./notifs.sh 20 whatsapp   # last 20 notifications, filtered
./gemini.sh "What is a tailnet?"
./gembatch.sh prompts.txt # lines of "name|prompt"
```

Requirements: `adb`, `python3`, `ffmpeg`, ImageMagick (`magick`, for `ui.sh gif`); ADBKeyboard on the phone for
`ui.sh type`; on the remote desktop Hyprland, `ydotool`, `wl-clipboard` and
the `hagent` helper.
