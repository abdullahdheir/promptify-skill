#!/usr/bin/env bash
# Copy a generated prompt to the clipboard and save it in history.
# Usage: copy.sh <file>   or   echo "prompt" | copy.sh
#        copy.sh --history-only <file>   save to history, leave the clipboard alone
set -u

history_only=0
if [ "${1:-}" = "--history-only" ]; then history_only=1; shift; fi

if [ $# -ge 1 ] && [ -f "$1" ]; then
  text="$(cat "$1")"
else
  text="$(cat)"
fi

if [ -z "${text//[[:space:]]/}" ]; then
  echo "promptify: empty prompt, nothing copied" >&2
  exit 1
fi

# History (best effort)
hist="${PROMPTIFY_HOME:-$HOME/.promptify}/history"
if mkdir -p "$hist" 2>/dev/null; then
  f="$hist/$(date +%Y%m%d-%H%M%S).md"
  printf '%s\n' "$text" > "$f" && ln -sf "$f" "$hist/../last.md" 2>/dev/null
fi

if [ "$history_only" = 1 ]; then
  echo "promptify: saved ${f:-(history unavailable)}"; exit 0
fi

copy() { printf '%s' "$text" | "$@" 2>/dev/null; }

if command -v pbcopy >/dev/null 2>&1 && copy pbcopy; then tool=pbcopy
elif [ -n "${WAYLAND_DISPLAY:-}" ] && command -v wl-copy >/dev/null 2>&1 && copy wl-copy; then tool=wl-copy
elif command -v xclip >/dev/null 2>&1 && copy xclip -selection clipboard; then tool=xclip
elif command -v xsel >/dev/null 2>&1 && copy xsel --clipboard --input; then tool=xsel
elif command -v clip.exe >/dev/null 2>&1 && copy clip.exe; then tool=clip.exe
elif command -v powershell.exe >/dev/null 2>&1 && copy powershell.exe -NoProfile -Command '$input | Set-Clipboard'; then tool=powershell
else
  echo "promptify: no clipboard tool found; copy the prompt manually (saved to ${f:-history})" >&2
  exit 2
fi

echo "promptify: copied $(printf '%s' "$text" | wc -c | tr -d ' ') chars via $tool${f:+ · saved $f}"
