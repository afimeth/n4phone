#!/bin/bash
# ui.sh: tap Android UI elements by text/content-desc (no blind coordinates)
[ -f "$(dirname "$0")/.env" ] && . "$(dirname "$0")/.env"  # optional local config, see .env.example
D=${ANDROID_SERIAL:?set ANDROID_SERIAL (adb devices)}
dump(){ adb -s $D shell uiautomator dump /sdcard/u.xml >/dev/null; adb -s $D shell cat /sdcard/u.xml; }
# tapel REGEX : tap center of first node whose text or content-desc matches REGEX
tapel(){ local b; b=$(dump | grep -oE "<node [^>]*(text|content-desc)=\"$1\"[^>]*>" | head -1 | grep -oE 'bounds="\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]"' | grep -oE '[0-9]+' | tr '\n' ' ')
  [ -z "$b" ] && { echo "NOTFOUND: $1"; return 1; }
  set -- $b; adb -s $D shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 )); echo "tapped"; }
has(){ dump | grep -qE "(text|content-desc)=\"$1\""; }
type(){ adb -s $D shell ime set com.android.adbkeyboard/.AdbIME >/dev/null; sleep 1; local b64; b64=$(printf %s "$1" | base64 -w0); adb -s $D shell am broadcast -a ADB_INPUT_B64 --es msg "$b64" >/dev/null; sleep 1; adb -s $D shell ime set com.google.android.inputmethod.latin/com.android.inputmethod.latin.LatinIME >/dev/null; echo typed; }
gif(){ local n=${1:-10} o=${2:-${N4PHONE_DATA_DIR:-$HOME/.local/share/n4phone}/clip.gif} t; t=$(mktemp -d); for i in $(seq -w 1 $n); do adb -s $D exec-out screencap -p > $t/f$i.png; sleep 1; done; mkdir -p "$(dirname "$o")"; magick $t/f*.png -resize 360x -delay 100 -loop 0 "$o"; rm -rf $t; echo "$o"; }
"$@"
