#!/usr/bin/env bash
# Install promptify into every AI CLI/IDE found on this machine (symlinks, so edits apply everywhere).
# Usage: ./install.sh            install
#        ./install.sh --uninstall remove the links
set -eu

SRC="$(cd "$(dirname "$0")/skills/promptify" && pwd)"
chmod +x "$SRC/scripts/copy.sh"

# tool-home : skills-dir
TARGETS=(
  "$HOME/.claude:$HOME/.claude/skills"     # Claude Code
  "$HOME/.codex:$HOME/.codex/skills"       # OpenAI Codex CLI
  "$HOME/.agents:$HOME/.agents/skills"     # shared agent-skills dir (npx skills, several tools)
  "$HOME/.gemini:$HOME/.gemini/skills"     # Gemini CLI / Antigravity
  "$HOME/.cursor:$HOME/.cursor/skills"     # Cursor
  "$HOME/.copilot:$HOME/.copilot/skills"   # GitHub Copilot CLI
)

for t in "${TARGETS[@]}"; do
  home="${t%%:*}"; dir="${t#*:}"; link="$dir/promptify"
  [ -d "$home" ] || continue
  if [ "${1:-}" = "--uninstall" ]; then
    [ -L "$link" ] && rm "$link" && echo "removed  $link"
    continue
  fi
  mkdir -p "$dir"
  if [ -e "$link" ] && [ ! -L "$link" ]; then
    echo "skipped  $link (a real folder exists there)"; continue
  fi
  ln -sfn "$SRC" "$link" && echo "linked   $link"
done
