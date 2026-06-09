#!/usr/bin/env bash
# config loading and validation for eval-done

EVAL_NOTIFY_TITLE="eval finished"
EVAL_NOTIFY_URGENCY="normal"
EVAL_NOTIFY_BACKEND="auto"
EVAL_NOTIFY_SOUND="false"

config_default_path() {
  printf '%s\n' "${EVAL_NOTIFY_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/eval-notify/config.json}"
}

config_json_string() {
  local blob=$1 key=$2
  printf '%s' "$blob" | tr '\n' ' ' |
    sed -n "s/.*\"$key\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" |
    head -n 1
}

config_json_bool() {
  local blob=$1 key=$2
  printf '%s' "$blob" | tr '\n' ' ' |
    sed -n "s/.*\"$key\"[[:space:]]*:[[:space:]]*\(true\|false\).*/\1/p" |
    head -n 1
}

config_validate_urgency() {
  case "$1" in
    low|normal|critical) return 0 ;;
    *) return 1 ;;
  esac
}

config_load() {
  local path=${1:-} blob value
  [ -n "$path" ] || path=$(config_default_path)
  EVAL_NOTIFY_TITLE="eval finished"
  EVAL_NOTIFY_URGENCY="normal"
  EVAL_NOTIFY_BACKEND="auto"
  EVAL_NOTIFY_SOUND="false"
  [ -r "$path" ] || return 0

  blob=$(cat -- "$path")

  value=$(config_json_string "$blob" title)
  [ -z "$value" ] || EVAL_NOTIFY_TITLE=$value

  value=$(config_json_string "$blob" backend)
  [ -z "$value" ] || EVAL_NOTIFY_BACKEND=$value

  value=$(config_json_string "$blob" urgency)
  if [ -n "$value" ] && config_validate_urgency "$value"; then
    EVAL_NOTIFY_URGENCY=$value
  fi

  value=$(config_json_bool "$blob" sound)
  [ -z "$value" ] || EVAL_NOTIFY_SOUND=$value

  return 0
}
