#!/usr/bin/env bash
# formatting helpers shared by the CLI and the tests

format_duration() {
  local total=${1:-0}
  if [ "$total" -lt 60 ]; then
    printf '%ds\n' "$total"
  elif [ "$total" -lt 3600 ]; then
    printf '%dm%02ds\n' "$((total / 60))" "$((total % 60))"
  else
    printf '%dh%02dm\n' "$((total / 3600))" "$(((total % 3600) / 60))"
  fi
}

status_label() {
  case "$1" in
    ok) printf 'ok\n' ;;
    fail) printf 'failed\n' ;;
    aborted) printf 'aborted\n' ;;
    *) return 1 ;;
  esac
}

build_heading() {
  local title=${1:-eval finished} status=${2:-ok} label
  label=$(status_label "$status") || return 1
  printf '%s: %s\n' "$title" "$label"
}
