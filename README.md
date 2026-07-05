# eval-notify

Desktop notification wrapper for finished evaluation runs. Point it at a small
JSON config, call it from the tail of your eval script, and it picks whatever
notifier the machine actually has. If nothing is installed it prints to stdout
and exits clean.

## Quick start

```
git clone https://github.com/ladsh2006/eval-notify
cd eval-notify
mkdir -p ~/.config/eval-notify
cp config/eval-notify.json ~/.config/eval-notify/config.json
```

Then at the end of an evaluation run:

```
bin/eval-done --status fail --duration 3725 --message "bundle sweep, 40 prompts"
```

With no notifier on the box the output is:

```
[normal] eval finished: failed
bundle sweep, 40 prompts
ran for 1h02m
```

## How it works

1. `config_load` reads `$XDG_CONFIG_HOME/eval-notify/config.json`, or
   `~/.config/eval-notify/config.json`, falling back to built-in defaults.
2. `notify_detect` looks for `notify-send`, then `osascript`, then
   `terminal-notifier`.
3. `notify_dispatch` sends to the first backend that answered, or returns 4 so
   the CLI prints the message itself.

Flags win over config values, config values win over defaults.

## Options

| Flag | Meaning | Default |
| --- | --- | --- |
| `-m, --message` | body text | `eval run finished` |
| `-t, --title` | heading prefix | config `title` |
| `-s, --status` | `ok`, `fail`, `aborted` | `ok` |
| `-d, --duration` | seconds, folded into the body | unset |
| `-u, --urgency` | `low`, `normal`, `critical` | `normal` |
| `-b, --backend` | `auto` or a backend name | `auto` |
| `-c, --config` | config path | XDG default |
| `-n, --dry-run` | print, never send | off |

## Config file

```json
{
  "title": "eval finished",
  "urgency": "normal",
  "sound": false,
  "backend": "auto"
}
```

Unknown keys are ignored. An invalid `urgency` drops back to `normal` instead of
killing the run.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | sent, printed, or help shown |
| 2 | bad arguments or unknown status |
| 3 | backend found but the send failed |

## Development

```
bash -n bin/eval-done lib/*.sh tests/run-tests.sh
tests/run-tests.sh
```

Nothing past bash, sed and tr is required.

## Limits

Linux and macOS only, no Windows toasts. The macOS branch does not escape quotes
in the body. `sound` is parsed and stored but nothing plays it yet.
