#!/usr/bin/env bash
# backend detection and dispatch for eval-done

notify_detect() {
  if command -v notify-send >/dev/null 2>&1; then
    printf 'notify-send\n'
  elif command -v osascript >/dev/null 2>&1; then
    printf 'osascript\n'
  elif command -v terminal-notifier >/dev/null 2>&1; then
    printf 'terminal-notifier\n'
  else
    printf 'stdout\n'
  fi
}

notify_resolve() {
  case "$1" in
    auto) notify_detect ;;
    notify-send|osascript|terminal-notifier|stdout) printf '%s\n' "$1" ;;
    *) return 2 ;;
  esac
}

notify_send_linux() {
  local heading=$1 body=$2 urgency=$3
  notify-send --urgency "$urgency" -- "$heading" "$body" >/dev/null 2>&1
}

notify_send_macos() {
  local heading=$1 body=$2
  osascript -e "display notification \"$body\" with title \"$heading\"" >/dev/null 2>&1
}

notify_send_terminal() {
  local heading=$1 body=$2
  terminal-notifier -title "$heading" -message "$body" >/dev/null 2>&1
}

notify_dispatch() {
  local backend=$1 heading=$2 body=$3 urgency=$4 resolved
  resolved=$(notify_resolve "$backend") || return 2
  case "$resolved" in
    notify-send) notify_send_linux "$heading" "$body" "$urgency" ;;
    osascript) notify_send_macos "$heading" "$body" ;;
    terminal-notifier) notify_send_terminal "$heading" "$body" ;;
    stdout) return 4 ;;
  esac
}
