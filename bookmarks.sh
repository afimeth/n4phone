#!/bin/bash
# bookmarks.sh [scrolls]: read X bookmarks on the Android phone, print only NEW items since last run
[ -f "$(dirname "$0")/.env" ] && . "$(dirname "$0")/.env"  # optional local config, see .env.example
D=${ANDROID_SERIAL:?set ANDROID_SERIAL (adb devices)}; N=${1:-8}; DIR=${N4PHONE_DATA_DIR:-$HOME/.local/share/n4phone}/x; mkdir -p $DIR
SEEN=$DIR/seen.txt; touch $SEEN; OUT=$DIR/bm-$(date +%F-%H%M).txt
adb -s $D shell 'am start -a android.intent.action.VIEW -d "https://x.com/i/bookmarks" com.twitter.android' >/dev/null; sleep 5
for i in $(seq 1 $N); do
  adb -s $D shell uiautomator dump /sdcard/u.xml >/dev/null
  adb -s $D shell cat /sdcard/u.xml | grep -oE '(text|content-desc)="[^"]{25,}"' | sed -E 's/^(text|content-desc)="//; s/"$//' \
    | grep -vE '^(Explain this post|Translated from|Profile image|Search Bookmarks)'
  adb -s $D shell input swipe 360 1300 360 350 500; sleep 2
done | python3 -c 'import sys,html;[print(html.unescape(l.rstrip())) for l in sys.stdin]' | awk '!s[$0]++' > $OUT
grep -vxF -f $SEEN $OUT > $DIR/new.txt || true; cat $OUT >> $SEEN; sort -u -o $SEEN $SEEN
echo "# $(wc -l < $DIR/new.txt) new lines  (full: $OUT)"; cat $DIR/new.txt
