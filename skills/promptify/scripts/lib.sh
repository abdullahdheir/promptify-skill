#!/usr/bin/env bash
# Promptify template library.
#   lib.sh list                              all templates (project first, then global)
#   lib.sh path <name>                       path of a template (project wins over global)
#   lib.sh save <name> <file> [--project] [--force]
#   lib.sh delete <name> [--project|--global]  moves it to ~/.promptify/trash
#   lib.sh last                              path of the last generated prompt
#   lib.sh dirs                              library locations
set -u

HOME_DIR="${PROMPTIFY_HOME:-$HOME/.promptify}"
GLOBAL="$HOME_DIR/library"
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
PROJECT="$ROOT/.promptify/prompts"

die() { echo "promptify: $1" >&2; exit "${2:-1}"; }
valid() { [[ "$1" =~ ^[a-z0-9][a-z0-9-]{0,48}$ ]] || die "invalid name '$1' (use lowercase letters, digits, dashes)"; }
desc() { sed -n 's/^description:[[:space:]]*//p' "$1" | head -1; }

cmd="${1:-list}"; shift || true

case "$cmd" in
  dirs) echo "project: $PROJECT"; echo "global:  $GLOBAL" ;;

  list)
    found=0
    for scope in project global; do
      [ "$scope" = project ] && d="$PROJECT" || d="$GLOBAL"
      [ -d "$d" ] || continue
      for f in "$d"/*.md; do
        [ -e "$f" ] || continue
        found=1
        printf '@%-24s %-8s %s\n' "$(basename "$f" .md)" "$scope" "$(desc "$f")"
      done
    done
    [ "$found" = 1 ] || echo "promptify: no templates yet — create one with --save <name>"
    ;;

  path)
    n="${1:-}"; n="${n#@}"; valid "$n"
    for d in "$PROJECT" "$GLOBAL"; do
      [ -f "$d/$n.md" ] && { echo "$d/$n.md"; exit 0; }
    done
    die "template '@$n' not found (see --list)" 4
    ;;

  save)
    n="${1:-}"; n="${n#@}"; src="${2:-}"; shift 2 || true
    valid "$n"; [ -f "$src" ] || die "source file not found: $src"
    d="$GLOBAL"; force=0
    for a in "$@"; do
      case "$a" in --project) d="$PROJECT" ;; --force) force=1 ;; esac
    done
    mkdir -p "$d"
    if [ -e "$d/$n.md" ] && [ "$force" = 0 ]; then die "'@$n' already exists at $d/$n.md (add --force to overwrite)" 3; fi
    cp "$src" "$d/$n.md" && echo "promptify: saved @$n → $d/$n.md"
    ;;

  delete)
    n="${1:-}"; n="${n#@}"; valid "$n"
    case "${2:-}" in --project) dirs=("$PROJECT") ;; --global) dirs=("$GLOBAL") ;; *) dirs=("$PROJECT" "$GLOBAL") ;; esac
    for d in "${dirs[@]}"; do
      if [ -f "$d/$n.md" ]; then
        mkdir -p "$HOME_DIR/trash"
        mv "$d/$n.md" "$HOME_DIR/trash/$n-$(date +%Y%m%d-%H%M%S).md"
        echo "promptify: moved @$n to $HOME_DIR/trash"; exit 0
      fi
    done
    die "template '@$n' not found" 4
    ;;

  last)
    [ -e "$HOME_DIR/last.md" ] && echo "$HOME_DIR/last.md" || die "no prompt generated yet" 4 ;;

  *) die "unknown command '$cmd' (list|path|save|delete|last|dirs)" ;;
esac
