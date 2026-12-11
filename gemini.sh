#!/bin/bash
# gemini.sh "question": ask Gemini in the GPU node's Firefox (an already signed-in session), print the answer.
# Assumes the Gemini tab is the focused Firefox tab. Hyprland lua + ydotool, scale 1.5.
# Screen coordinates below match one specific display layout; adjust for yours.
[ -f "$(dirname "$0")/.env" ] && . "$(dirname "$0")/.env"  # optional local config, see .env.example
Q="$1"; [ -z "$Q" ] && { echo 'usage: gemini.sh "question"'; exit 1; }
B=$(printf '%s' "$Q" | base64 -w0)
ssh "${GPU_HOST:-gpu-node}" "bash -s $B" <<'R'
export XDG_RUNTIME_DIR=/run/user/$(id -u); export WAYLAND_DISPLAY=$(ls $XDG_RUNTIME_DIR | grep -m1 '^wayland-[0-9]$'); export HYPRLAND_INSTANCE_SIGNATURE=$(ls $XDG_RUNTIME_DIR/hypr | head -1)
Q=$(printf '%s' "$1" | base64 -d); mv(){ hyprctl dispatch "hl.dsp.cursor.move({x=$1,y=$2})" >/dev/null; sleep 0.25; }
grab(){ mv 400 280; ydotool click 0xC0; sleep 0.2; ydotool key 29:1 30:1 30:0 29:0 29:1 46:1 46:0 29:0; sleep 0.6; wl-paste -t 'text/plain;charset=utf-8' 2>/dev/null; }
mv 527 551; ydotool click 0xC0; sleep 0.3
printf '%s' "$Q" | wl-copy; sleep 0.3; ydotool key 29:1 47:1 47:0 29:0; sleep 0.5; ydotool key 28:1 28:0
key=$(printf '%s' "$Q" | head -c 40)
ans(){ grab | awk -v k="$key" 'index($0,k){f=NR} {a[NR]=$0} END{for(i=f+1;i<=NR;i++) print a[i]}' | sed -E '/^Gemini (is AI|bir yapay zeka)/,$d'; }
sleep 10; prev=""; n=0
for i in $(seq 1 60); do a=$(ans); w=$(printf '%s' "$a" | wc -w)
  if [ "$w" -gt 12 ] && [ "$a" = "$prev" ]; then n=$((n+1)); [ $n -ge 2 ] && break; else n=0; fi
  prev=$a; sleep 5; done
printf '%s\n' "$a"
R
