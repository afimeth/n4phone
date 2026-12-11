#!/bin/bash
# gemdl.sh NAME : download the latest Gemini video on the GPU node (toolbar at 614,662 after End), copy to CLIP_DIR/NAME.mp4, print info
[ -f "$(dirname "$0")/.env" ] && . "$(dirname "$0")/.env"  # optional local config, see .env.example
H=${GPU_HOST:-gpu-node}; RDL=${REMOTE_DOWNLOADS:-'~/Downloads'}; DATA=${N4PHONE_DATA_DIR:-$HOME/.local/share/n4phone}
N=$1; DST=${CLIP_DIR:-$DATA/clips}; SHEETS=${SHEET_DIR:-$DATA/sheets}; mkdir -p $DST $SHEETS
before=$(ssh $H "/usr/bin/ls -t $RDL/gemini_generated_video_*.mp4 2>/dev/null | head -1")
ssh $H 'hagent click 614 662; sleep 1.5; hagent click 715 412'
for i in $(seq 1 20); do after=$(ssh $H "/usr/bin/ls -t $RDL/gemini_generated_video_*.mp4 2>/dev/null | head -1"); [ "$before" != "$after" ] && break; sleep 2; done
[ "$before" = "$after" ] && { echo "NO NEW DOWNLOAD"; exit 1; }
scp -q "$H:$after" $DST/$N.mp4 && ssh $H 'hagent key esc' && ffprobe -v error -show_entries format=duration -of csv=p=0 $DST/$N.mp4
ffmpeg -v error -y -i $DST/$N.mp4 -vf "fps=1,scale=360:-1,tile=5x2" -frames:v 1 $SHEETS/$N-sheet.png && echo sheet-ok
