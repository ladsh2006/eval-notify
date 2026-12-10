#!/usr/bin/env bash
# plain bash checks for eval-done, no harness needed
set -u

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(dirname -- "$here")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

# shellcheck source=../lib/config.sh
. "$root/lib/config.sh"
# shellcheck source=../lib/notify.sh
. "$root/lib/notify.sh"
# shellcheck source=../lib/text.sh
. "$root/lib/text.sh"

check() {
  local label=$1 expected=$2 actual=$3
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s (want %s, got %s)\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

check "45 seconds" "45s" "$(format_duration 45)"
check "90 seconds" "1m30s" "$(format_duration 90)"
check "3725 seconds" "1h02m" "$(format_duration 3725)"
check "status fail" "failed" "$(status_label fail)"
check "status ok" "ok" "$(status_label ok)"
status_label nonsense
check "unknown status rc" "1" "$?"
check "heading" "eval finished: aborted" "$(build_heading 'eval finished' aborted)"

printf '%s\n' '{"title": "nightly eval", "urgency": "critical", "backend": "stdout", "sound": true}' >"$work/good.json"
config_load "$work/good.json"
check "config title" "nightly eval" "$EVAL_NOTIFY_TITLE"
check "config urgency" "critical" "$EVAL_NOTIFY_URGENCY"
check "config backend" "stdout" "$EVAL_NOTIFY_BACKEND"
check "config sound" "true" "$EVAL_NOTIFY_SOUND"

config_load "$work/absent.json"
check "missing config title" "eval finished" "$EVAL_NOTIFY_TITLE"
check "missing config urgency" "normal" "$EVAL_NOTIFY_URGENCY"

printf '%s\n' '{"urgency": "loud"}' >"$work/bad.json"
config_load "$work/bad.json"
check "bad urgency falls back" "normal" "$EVAL_NOTIFY_URGENCY"

check "urgency low accepted" "0" "$(config_validate_urgency low; printf '%s' "$?")"
check "urgency critical accepted" "0" "$(config_validate_urgency critical; printf '%s' "$?")"
check "urgency junk rejected" "1" "$(config_validate_urgency junk; printf '%s' "$?")"

check "resolve stdout" "stdout" "$(notify_resolve stdout)"
auto=$(notify_resolve auto)
case "$auto" in
  notify-send|osascript|terminal-notifier|stdout) auto_ok=1 ;;
  *) auto_ok=0 ;;
esac
check "resolve auto is known" "1" "$auto_ok"
notify_resolve bogus
check "resolve bogus rc" "2" "$?"

out=$("$root/bin/eval-done" --config "$work/absent.json" --dry-run --status fail --duration 3725 --message "bundle sweep")
check "dry run heading" "1" "$(printf '%s\n' "$out" | grep -c 'eval finished: failed')"
check "dry run body" "1" "$(printf '%s\n' "$out" | grep -c 'bundle sweep')"
check "dry run duration" "1" "$(printf '%s\n' "$out" | grep -c 'ran for 1h02m')"

"$root/bin/eval-done" --status nope >/dev/null 2>&1
check "bad status exit" "2" "$?"

if [ "$failures" -gt 0 ]; then
  printf '%d check(s) failed\n' "$failures"
  exit 1
fi
printf 'all checks passed\n'
