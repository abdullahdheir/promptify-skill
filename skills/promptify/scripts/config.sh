#!/usr/bin/env bash
# Promptify user settings (~/.promptify/config).
#   config.sh get <key>          prints the value, or the default
#   config.sh set <key> <value>
#   config.sh list
# Keys: mode = copy | review | run   (default: copy)
set -u

FILE="${PROMPTIFY_HOME:-$HOME/.promptify}/config"
die() { echo "promptify: $1" >&2; exit "${2:-1}"; }

default() { case "$1" in mode) echo copy ;; *) echo "" ;; esac; }
check() {
  case "$1" in
    mode) [[ "$2" =~ ^(copy|review|run)$ ]] || die "mode must be copy, review or run" ;;
    *) die "unknown key '$1' (known: mode)" ;;
  esac
}
read_key() { [ -f "$FILE" ] && sed -n "s/^$1=//p" "$FILE" | tail -1; }

case "${1:-list}" in
  get)
    k="${2:-}"; check "$k" "$(default "$k")"
    v="$(read_key "$k")"; echo "${v:-$(default "$k")}" ;;
  set)
    k="${2:-}"; v="${3:-}"; check "$k" "$v"
    mkdir -p "$(dirname "$FILE")"
    { [ -f "$FILE" ] && grep -v "^$k=" "$FILE"; echo "$k=$v"; } > "$FILE.tmp" && mv "$FILE.tmp" "$FILE"
    echo "promptify: default $k = $v" ;;
  list)
    echo "mode=$("$0" get mode)" ;;
  *) die "usage: config.sh get|set|list" ;;
esac
