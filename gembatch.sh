#!/bin/bash
# gembatch.sh FILE : lines "name|prompt" -> sequential Gemini Veo generation + download
# Click coordinates match one specific display layout; adjust for yours.
[ -f "$(dirname "$0")/.env" ] && . "$(dirname "$0")/.env"  # optional local config, see .env.example
H=${GPU_HOST:-gpu-node}
while IFS='|' read -r name prompt; do
  [ -z "$name" ] && continue
  P=$(printf '%s' "$prompt" | base64 -w0)
  ssh $H "bash -s" <<EOS
hagent click 152 309; sleep 3; hagent click 477 569; sleep 1.5; hagent click 580 905; sleep 2.5; hagent click 1127 828; sleep 1.2; hagent click 1000 708; sleep 1; hagent click 700 692; sleep 0.5
hagent type "\$(echo $P | base64 -d)"; sleep 1; hagent click 1370 754
EOS
  sleep 160; ssh $H 'hagent click 300 400; hagent key end; sleep 1.5'
  "$(dirname "$0")/gemdl.sh" "$name" && echo "OK $name" || echo "FAIL $name"
done < "$1"
