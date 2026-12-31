# Bash

- [Structure](#structure)
- [Functions](#functions)
- [Template](#template)
- [Traps](#traps)

## Structure

1. `#!/usr/bin/env bash` and `set -uo pipefail`. No `set -e` here, because the interface handles errors itself. Steps run with it.
2. Values: `NAME`, `LOGO`, `LOG`, defaults.
3. `assets/ui.sh`, unchanged.
4. Steps, checks and questions.
5. Arguments, then `ui_start`, `need_root`, questions, steps, result.

The base needs Bash 4.4 or newer. If a target has an older one, adapt the base and test it there. Names in capitals and of one letter belong to the base. Your own values may be in capitals when they are set at the top and do not appear in `ui.sh`.

## Functions

| Call | Does |
| --- | --- |
| `ui_start` | Opens the screen. Afterwards every end of the script restores the terminal |
| `need_root "$@"` | Asks for root rights and starts the script again with sudo |
| `choose question index option...` | `REPLY` is the index. Status 1 means Esc |
| `ask question default [check] [secret]` | `REPLY` is the text. The check gets the text, sets `WHY` and returns 1 when it is wrong |
| `fact label value` | Adds a line to the next overview or result |
| `confirm question first second [2]` | Shows the facts and two buttons. Status 0 for the first. With `2` the second is selected, for dangerous things |
| `PAGES=(...)`, `PAGE=0` | List of setup pages at the left and the current one |
| `step name function [seconds]` | Adds a step. Give the seconds you measured in the test to all steps, then the time left is shown |
| `run_all title` | Runs the steps. Status 0 done, 1 kept for later, 2 undone. `FAILED` and `CAUSE` tell more |
| `result ok\|warn text` | Last screen with the facts, which also stay in the terminal |
| `took` | `REPLY` is the time of all steps |

Inside a step:

| Call | Does |
| --- | --- |
| `fail text` | Stops with a cause for the user |
| `backup file` | Keeps a copy of a file and notes how to restore it. Call it before the change |
| `undo command...` | Notes how to take back what was just done |
| `run_undo` | Takes back everything since the first run, newest first. Use it as the step for Remove. "Undo changes" after an error only takes back the current run |
| `download address file [sha256]` | With progress and check |
| `progress done total` | Bar for anything else, in bytes |

Output of programs goes to the log and the last lines to the screen by itself.

## Template

```bash
#!/usr/bin/env bash
set -uo pipefail

NAME=Notes
LOGO=()
LOG=/var/log/notes-setup.log
PORT=8080
DATA=/srv/notes

# Insert assets/ui.sh here

is_port() { [[ $1 =~ ^[0-9]{2,5}$ ]] && ((10#$1 < 65536)) || { WHY='Not a port, such as 8080'; return 1; }; }

check_system() {
  (($(df --output=avail -k / | tail -n 1) > 500000)) || fail 'Less than 500 MB free'
  if (exec 9<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; then fail "Port $PORT is in use"; fi
  echo "Port $PORT is free"
}
make_folder() {
  [[ -d $DATA ]] && return 0
  mkdir -p "$DATA"
  undo rmdir --ignore-fail-on-non-empty -- "$DATA"
}
write_settings() {
  backup "$DATA/notes.conf"
  if grep -qs '^port = ' "$DATA/notes.conf"; then
    sed -i "s/^port = .*/port = $PORT/" "$DATA/notes.conf"
  else
    printf 'port = %s\n' "$PORT" >>"$DATA/notes.conf"
  fi
  chmod 640 "$DATA/notes.conf"
}

questions() {
  local rc
  PAGES=(Port Overview) PAGE=0
  while ((PAGE < ${#PAGES[@]})); do
    rc=0
    case $PAGE in
      0) if ask 'Which port should it use?' "$PORT" is_port; then PORT=$REPLY; else rc=1; fi ;;
      1) fact Port "$PORT"; fact Folder "$DATA"; confirm 'Ready to install' Install Back || rc=1 ;;
    esac
    if ((!rc)); then PAGE=$((PAGE + 1)); elif ((PAGE)); then PAGE=$((PAGE - 1)); else return 1; fi
  done
}

for arg in "$@"; do
  case $arg in
    --yes) YES=1 ;;
    *) echo "Usage: $0 [--yes]" >&2; exit 2 ;;
  esac
done

ui_start
need_root "$@"
[[ -r $DATA/notes.conf ]] && PORT=$(sed -n 's/^port = //p' "$DATA/notes.conf")
questions || { result warn Cancelled; exit 0; }
step 'System check' check_system
step Folder make_folder
step Settings write_settings
run_all Installation && rc=0 || rc=$?
case $rc in
  0) took; time=$REPLY; fact Folder "$DATA"; fact Log "$LOG"; result ok "Ready in $time" ;;
  1) fact Reason "$CAUSE"; fact Log "$LOG"; fact Next "sudo $0"; result warn "Stopped at ${STEPS[FAILED]}"; exit 1 ;;
  2) result ok 'All changes undone' ;;
esac
```

## Traps

- `set -e` does nothing inside a function that is called with `if`, `&&` or `||`, not even in a subshell that sets it again. The base gives each step its own Bash for this reason. Call helpers inside a step on a line of their own.
- A step cannot change values of the script, because it is another process. Work them out before `run_all` or write them to a file.
- Steps have no keyboard. Use `apt-get -y` with `DEBIAN_FRONTEND=noninteractive`, `ssh -o BatchMode=yes` and similar, and ask everything before.
- apt waits when another process holds its lock, which is usual right after the first start of a server. Add `-o DPkg::Lock::Timeout=120`.
- `local x=$(command)` hides the error of the command. Declare first, then assign.
- Quote every path and value. Put `--` before names that come from outside.
- Write a settings file to a temporary file beside it, check it, for example with `nginx -t` or `sshd -t`, then move it.
- Never run or read commands as root from a place where others can write, such as `/tmp`. The base refuses an undo file that others can change.
- A program that starts in the background of a step ends with a cancel. Services belong to systemd.
