#!/usr/bin/env bash
# macOS and Linux counterpart of speak.ps1.
#   play     stdin is the JSON request body; fetch the audio and play it
#   search   stdin is a voice name; print the API's JSON answer
#   presets  print TALK_VOICES
# Settings come from the environment or ~/.config/talk/env.
set -euo pipefail

config="$HOME/.config/talk/env"
if [ -f "$config" ]; then . "$config"; fi

mode="${1:-play}"
if [ "$mode" = presets ]; then
  printf '%s' "${TALK_VOICES:-}"
  exit 0
fi

[ -n "${FISH_API_KEY:-}" ] || { echo 'FISH_API_KEY is not set' >&2; exit 1; }
# the key goes to curl in a private file so it never shows in the process list
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
(umask 077; printf 'Authorization: Bearer %s\n' "$FISH_API_KEY" > "$dir/auth")

if [ "$mode" = search ]; then
  curl -fsS --max-time 30 -G -H @"$dir/auth" --data-urlencode "title=$(cat)" \
    --data 'sort_by=task_count&page_size=1' https://api.fish.audio/model
  exit 0
fi

if command -v afplay >/dev/null; then player=(afplay)
elif command -v mpv >/dev/null; then player=(mpv --no-video --really-quiet)
elif command -v ffplay >/dev/null; then player=(ffplay -nodisp -autoexit -loglevel error)
elif command -v mpg123 >/dev/null; then player=(mpg123 -q)
else echo 'no audio player found, install mpv, ffmpeg or mpg123' >&2; exit 1
fi

# shortcut: retries every failure once, a bad key included; curl cannot filter by status
curl -fsS --max-time 50 --retry 1 --retry-delay 1 --retry-all-errors -H @"$dir/auth" -H "model: ${FISH_MODEL:-s3-pro-free}" \
  -H 'Content-Type: application/json' --data-binary @- -o "$dir/talk.mp3" https://api.fish.audio/v1/tts
"${player[@]}" "$dir/talk.mp3"
