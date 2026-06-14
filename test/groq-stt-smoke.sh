#!/usr/bin/env bash
# Confirms the Groq STT endpoint accepts an OGG/Opus clip (Telegram's voice
# format) and returns JSON with a `text` field — the integration contract used
# by transcribeAudio() in server.ts. Requires GROQ_API_KEY in the environment.
#
# This validates endpoint + auth + multipart + OGG acceptance + response shape.
# It does NOT validate transcription accuracy (a synthetic tone yields empty or
# hallucinated text); accuracy is validated by the end-to-end voice-note test.
set -euo pipefail
: "${GROQ_API_KEY:?set GROQ_API_KEY}"
MODEL="${GROQ_STT_MODEL:-whisper-large-v3}"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

ffmpeg -hide_banner -loglevel error -f lavfi -i "sine=frequency=300:duration=3" \
  -c:a libopus "$tmp/clip.ogg"

resp="$(curl -s -w '\n%{http_code}' \
  https://api.groq.com/openai/v1/audio/transcriptions \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -F "file=@$tmp/clip.ogg;type=audio/ogg" \
  -F "model=$MODEL")"
code="$(printf '%s' "$resp" | tail -n1)"
body="$(printf '%s' "$resp" | sed '$d')"

echo "HTTP $code"
echo "$body"
if [ "$code" = "200" ] && printf '%s' "$body" | grep -q '"text"'; then
  echo "PASS: Groq STT contract OK (200 + text field)"
else
  echo "FAIL: unexpected response"; exit 1
fi
