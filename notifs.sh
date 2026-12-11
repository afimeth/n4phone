#!/bin/bash
# notifs.sh [N] [filter]: last N phone notifications from the watcher log on the server node
[ -f "$(dirname "$0")/.env" ] && . "$(dirname "$0")/.env"  # optional local config, see .env.example
ssh "${WATCH_HOST:-server-node}" "tail -n ${1:-20} ${NOTIF_LOG:-~/n4watch/phone-notifs.jsonl}" | { [ -n "$2" ] && grep -i "$2" || cat; }
