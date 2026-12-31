# ui ---------------------------------------------------------------
# Copy this part unchanged into the script. Colors and layout live here only.

shopt -s extglob
ESC=$'\e'
LIVE=0 YES=0 PID='' TOP=0 PULSE=0 KEY='' REPLY='' WHY=''
ROWS=24 COLS=80 W=74 AW=74 P='   '
OUT=() AREA=() LAST=() L=() FACTS=() PAGES=() PAGE=0
STEPS=() RUN=() TIME=() STATE=() TOOK=() FAILED=-1 CAUSE='' TICK=0 OK=OK
: "${NAME:=Setup}"
if [[ -z ${LOG:-} ]]; then LOG=$HOME; ((EUID)) || LOG=/var/log; LOG+="/${NAME// /-}-setup.log"; fi
: "${UNDO:=$LOG.undo}" "${SAVED:=}"
declare -p LOGO >/dev/null 2>&1 || LOGO=()

ui_start() {
  TMP=$(mktemp -d) || exit 1
  trap ui_end EXIT
  trap 'ui_cancel' INT TERM HUP
  # Keys come from the terminal, so a script that arrives through a pipe can still ask
  if [[ -t 1 && ${TERM:-dumb} != dumb ]]; then
    if [[ -t 0 ]]; then exec 3<&0; LIVE=1; elif { exec 3</dev/tty; } 2>/dev/null; then LIVE=1; fi
  fi
  N="${ESC}[0m" B='' A='' G='' R='' Y='' D='' LOW='' SHADE='' ROW='' FA='' FG='' FY=''
  if ((!LIVE)); then N=''; return 0; fi
  ui_colors
  SAVED=$(stty -g <&3)
  stty -echo <&3
  printf '%s' "${ESC}[?1049h${ESC}[?25l${ESC}[2J"
  TOP=1
  ui_unicode
  trap 'LAST=()' WINCH
}

ui_colors() {
  local n
  n=$(tput colors 2>/dev/null || echo 8)
  B="${ESC}[1m"
  if [[ -n ${NO_COLOR:-} ]]; then
    ROW=$B FA="${ESC}[7m" FG="${ESC}[7m" FY="${ESC}[7m"
  elif [[ ${COLORTERM:-} == @(truecolor|24bit) ]]; then
    A="${ESC}[38;2;63;220;245m" G="${ESC}[38;2;75;215;155m" R="${ESC}[38;2;255;112;136m" Y="${ESC}[38;2;245;184;77m"
    D="${ESC}[38;2;150;150;156m" LOW="${ESC}[38;2;30;110;124m" SHADE="${ESC}[48;2;34;34;39m" ROW="${ESC}[48;2;20;58;66m"
    FA="${ESC}[48;2;63;220;245m${ESC}[38;2;6;34;42m" FG="${ESC}[48;2;75;215;155m${ESC}[38;2;4;38;26m"
    FY="${ESC}[48;2;245;184;77m${ESC}[38;2;46;28;0m"
  elif ((n >= 256)); then
    A="${ESC}[38;5;81m" G="${ESC}[38;5;78m" R="${ESC}[38;5;204m" Y="${ESC}[38;5;215m" D="${ESC}[38;5;247m" LOW="${ESC}[38;5;30m"
    SHADE="${ESC}[48;5;235m" ROW="${ESC}[48;5;23m" FA="${ESC}[48;5;81m${ESC}[38;5;16m" FG="${ESC}[48;5;78m${ESC}[38;5;16m"
    FY="${ESC}[48;5;215m${ESC}[38;5;16m"
  else
    A="${ESC}[36m" G="${ESC}[32m" R="${ESC}[31m" Y="${ESC}[33m" D='' LOW="${ESC}[34m" ROW="${ESC}[44m"
    FA="${ESC}[46m${ESC}[30m" FG="${ESC}[42m${ESC}[30m" FY="${ESC}[43m${ESC}[30m"
  fi
}

# Asks the terminal how wide a check mark is, because the locale of a fresh server is often wrong
ui_unicode() {
  local place='' have
  printf '%s' "${ESC}[1;1H√${ESC}[6n"
  IFS= read -rsd R -t 1 place <&3 || place=''
  printf '%s' "${ESC}[2J"
  OK='√' BAD='×' DOT='·' FULL='█' EMPTY='░' H='─' V='│' TL='┌' TR='┐' BL='└' BR='┘' UD='↑↓' LR='← →' SPIN=(· · • • ● ● • •)
  have=$(locale -a 2>/dev/null | awk 'tolower($0) ~ /^(c|en_us)\.utf-?8$/ {print; exit}')
  if [[ $place == *';2' ]] && { [[ $(locale charmap 2>/dev/null) == UTF-8 ]] || [[ -n $have ]]; }; then
    [[ $(locale charmap 2>/dev/null) == UTF-8 ]] || export LC_ALL=$have
    return 0
  fi
  LOGO=() OK='+' BAD='x' DOT='.' FULL='#' EMPTY='.' H='-' V='|' TL='+' TR='+' BL='+' BR='+' UD='Up/Down' LR='Left/Right' SPIN=('|' '/' '-' "\\")
}

ui_leave() {
  ((TOP)) || return 0
  TOP=0
  printf '%s' "$N${ESC}[?1049l${ESC}[?25h"
  stty "$SAVED" <&3
}

ui_end() {
  local code=$?
  trap - EXIT INT TERM HUP WINCH
  stop_step
  ui_leave
  rm -rf "$TMP"
  # A read that is interrupted puts back its own terminal settings when Bash ends, so another program has the last word
  [[ -z $SAVED ]] || exec sh -c 'stty "$1" <&3; exit "$2"' sh "$SAVED" "$code"
  exit "$code"
}

ui_cancel() {
  stop_step
  ui_leave
  printf '\n %s!%s Cancelled   %sLog  %s%s\n\n' "$Y" "$N" "$D" "$LOG" "$N"
  exit 130
}

stop_step() { [[ -n $PID ]] && kill -- "-$PID" 2>/dev/null; PID=''; return 0; }

# text -------------------------------------------------------------

rep() { printf -v REPLY '%*s' "$(($2 > 0 ? $2 : 0))" ''; REPLY=${REPLY// /$1}; }

plain() { REPLY=${1//"${ESC}["*([0-9;?])[A-Za-z]/}; }

fit() {
  local text=$1 width=$2 left chunk out=''
  plain "$text"
  left=$((width - ${#REPLY}))
  if ((left >= 0)); then printf -v REPLY '%s%*s' "$text" "$left" ''; return 0; fi
  left=$width
  while [[ -n $text ]]; do
    chunk=${text%%"$ESC"*}
    out+=${chunk:0:left} left=$((left > ${#chunk} ? left - ${#chunk} : 0)) text=${text:${#chunk}}
    if [[ -n $text ]]; then chunk=${text%%m*}m out+=$chunk text=${text:${#chunk}}; fi
  done
  REPLY=$out$N
}

center() { plain "$1"; local n=$((($2 - ${#REPLY}) / 2)); printf -v REPLY '%*s%s' "$((n > 0 ? n : 0))" '' "$1"; fit "$REPLY" "$2"; }

fill() { fit "$2" "$3"; REPLY="$1${REPLY//"$N"/$N$1}$N"; }

clock() {
  if (($1 < 60)); then REPLY="$1s"
  elif (($1 < 3600)); then REPLY="$(($1 / 60))m $(($1 % 60))s"
  else REPLY="$(($1 / 3600))h $(($1 % 3600 / 60))m"; fi
}

size() {
  local units=(KB MB GB TB) unit=1024 i=0
  while (($1 / unit >= 1024 && i < 3)); do unit=$((unit * 1024)) i=$((i + 1)); done
  REPLY="$(($1 / unit)).$(($1 * 10 / unit % 10)) ${units[i]}"
}

fact() { local s; printf -v s '%-12s' "$1"; FACTS+=("$D$s$N $A$2$N"); }

# screen -----------------------------------------------------------

begin() {
  local line
  if ((!${#LAST[@]})); then
    read -r ROWS COLS < <(stty size <&3 2>/dev/null || echo 24 80)
    ((ROWS > 0 && COLS > 0)) || ROWS=24 COLS=80
    P='   '
    ((COLS < 80)) && P=' '
    W=$((COLS - 2 * ${#P}))
    printf '%s' "$N${ESC}[2J"
  fi
  OUT=() AREA=() AW=$W
  if ((ROWS > 27 && ${#LOGO[@]} == 3)) && ((${#LOGO[0]} <= W)); then
    OUT+=('')
    for line in "${LOGO[@]}"; do center "$A$line$N" "$W"; OUT+=("$REPLY"); done
  else center "$B$A$NAME$N" "$W"; OUT+=("$REPLY")
  fi
  OUT+=('')
  if ((${#PAGES[@]})); then
    if ((W >= 74)); then AW=$((W - 24)); else OUT+=("$D$((PAGE + 1))/${#PAGES[@]}$N  $B$A${PAGES[PAGE]}$N" ''); fi
  fi
}

# Puts the lines of L into a frame: box title color
box() {
  local line top
  plain "$1"
  rep "$H" $((AW - ${#REPLY} - 5)) && top=$REPLY
  AREA+=("$2$TL$H$N $B$1$N $2$top$TR$N")
  for line in "${L[@]}"; do fit "$line" $((AW - 4)); AREA+=("$2$V$N $REPLY $2$V$N"); done
  rep "$H" $((AW - 2))
  AREA+=("$2$BL$REPLY$BR$N")
  L=()
}

banner() { fill "$1" '' "$AW"; AREA+=("$REPLY"); fill "$1" "  $B$2" "$AW"; AREA+=("$REPLY"); fill "$1" '' "$AW"; AREA+=("$REPLY"); }

keys() {
  local text=' '
  while (($#)); do text+="$B$A$1$N $2    "; shift 2; done
  fill "$SHADE" "$text" "$AW"
  AREA+=('' "$REPLY")
}

show() {
  local i line list=() count
  if ((${#PAGES[@]} && AW < W)); then
    for i in "${!PAGES[@]}"; do
      if ((i < PAGE)); then list+=("$G$OK ${PAGES[i]}$N"); elif ((i == PAGE)); then fit "  ${PAGES[i]}" 18; list+=("$FA$B$REPLY$N"); else list+=("$D  ${PAGES[i]}$N"); fi
    done
    local main=("${AREA[@]}") keep=$AW
    AREA=() AW=22 L=("${list[@]}")
    box Setup "$D"
    count=$((${#AREA[@]} > ${#main[@]} ? ${#AREA[@]} : ${#main[@]}))
    for ((i = 0; i < count; i++)); do fit "${AREA[i]:-}" 22; OUT+=("$REPLY  ${main[i]:-}"); done
    AW=$keep
  else OUT+=("${AREA[@]}")
  fi
  line=''
  for ((i = 0; i < ROWS; i++)); do
    if ((i >= ${#LAST[@]})) || [[ ${LAST[i]} != "${OUT[i]:-}" ]]; then line+="${ESC}[$((i + 1));1H$P${OUT[i]:-}$N${ESC}[K"; fi
    LAST[i]=${OUT[i]:-}
  done
  printf '%s' "$line"
}

# Waits for a key, KEY is empty when only the picture has to change
key() {
  local rest='' code=0
  KEY=''
  IFS= read -rsn1 -t 0.6 KEY <&3 || code=$?
  if ((code > 128)); then PULSE=$((1 - PULSE)); return 0; fi
  ((code)) && exit 1
  PULSE=0
  case $KEY in
    '') KEY=enter ;;
    $'\x7f' | $'\b') KEY=back ;;
    "$ESC")
      KEY=esc
      IFS= read -rsn1 -t 0.05 rest <&3 || return 0
      KEY=''
      [[ $rest == ['[O'] ]] || return 0
      while IFS= read -rsn1 -t 0.05 rest <&3; do [[ $rest == [0-9\;] ]] || break; done
      case $rest in A) KEY=up ;; B) KEY=down ;; C) KEY=right ;; D) KEY=left ;; esac
      ;;
    [[:cntrl:]]) KEY='' ;;
  esac
}

flush() { while IFS= read -rsn1 -t 0.01 <&3; do :; done; return 0; }

edge() { if ((PULSE)); then REPLY=$LOW; else REPLY=$A; fi; }

need_terminal() { ((YES)) && return 0; echo "$NAME needs a terminal, or --yes for the defaults" >&2; exit 2; }

entries() {
  local pos=$1 width=$2 i=0 name
  shift 2
  for name; do
    if ((i == pos)); then fit "  $name" "$width"; L+=("$FA$B$REPLY$N"); else L+=("  $name"); fi
    i=$((i + 1))
  done
}

# choose question index option...   REPLY is the index, status 1 means Esc
choose() {
  local question=$1 pos=$2
  shift 2
  if ((!LIVE)); then need_terminal; REPLY=$pos; return 0; fi
  flush
  while :; do
    begin
    L=('')
    entries "$pos" $((AW - 4)) "$@"
    L+=('')
    edge; box "$question" "$REPLY"
    keys "$UD" Select Enter Next Esc Back
    show; key
    case $KEY in
      up) pos=$(((pos + $# - 1) % $#)) ;;
      down) pos=$(((pos + 1) % $#)) ;;
      enter) REPLY=$pos; return 0 ;;
      esc) return 1 ;;
    esac
  done
}

# ask question default [check] [secret]   REPLY is the text, status 1 means Esc
# check gets the text and sets WHY when it is wrong
ask() {
  local question=$1 default=$2 check=${3:-} secret=${4:-} text='' seen width line
  WHY=''
  if ((!LIVE)); then
    need_terminal
    if [[ -n $check ]] && ! "$check" "$default"; then echo "$NAME: $question $WHY" >&2; exit 2; fi
    REPLY=$default
    return 0
  fi
  flush
  while :; do
    begin
    width=$((AW - 4))
    seen=$text
    [[ -n $secret ]] && seen=${text//?/*}
    ((${#seen} > width - 5)) && seen=${seen: -$((width - 5))}
    if [[ -n $seen ]]; then line="$seen${ESC}[7m $N"
    elif [[ -n $default && -z $secret ]]; then line="${ESC}[7m${default:0:1}$N$D${default:1}$N"
    else line="${ESC}[7m $N"; fi
    rep "$H" $((width - 2))
    L=('' "$A$TL$REPLY$TR$N")
    fit "$line" $((width - 4)); L+=("$A$V$N $REPLY $A$V$N")
    rep "$H" $((width - 2)); L+=("$A$BL$REPLY$BR$N")
    if [[ -n $WHY ]]; then L+=("$R$BAD $WHY$N"); else L+=(''); fi
    edge; box "$question" "$REPLY"
    keys Enter Next Esc Back
    show; key
    case $KEY in
      enter)
        REPLY=${text:-$default} WHY=''
        if [[ -z $check ]] || "$check" "$REPLY"; then return 0; fi
        ;;
      back) text=${text%?} WHY='' ;;
      esc) return 1 ;;
      ?) text+=$KEY WHY='' ;;
    esac
  done
}

# confirm question first second [2]   Shows FACTS above the buttons. The last value selects the second button.
# Status 0 is the first button, 1 the second or Esc
confirm() {
  local question=$1 first=$2 second=$3 pos=$((${4:-1} - 1)) one two
  if ((!LIVE)); then need_terminal; FACTS=(); return "$pos"; fi
  flush
  while :; do
    begin
    one="$SHADE   $first   $N" two="$SHADE   $second   $N"
    if ((pos)); then two="$FA$B   $second   $N"; else one="$FA$B   $first   $N"; fi
    L=('')
    if ((${#FACTS[@]})); then L+=("${FACTS[@]}" ''); fi
    L+=("$one   $two" '')
    edge; box "$question" "$REPLY"
    keys "$LR" Select Enter OK
    show; key
    case $KEY in
      left | right | up | down) pos=$((1 - pos)) ;;
      enter) FACTS=(); return "$pos" ;;
      esc) FACTS=(); return 1 ;;
    esac
  done
}

need_root() {
  ((EUID == 0)) && return 0
  if ((!LIVE)) || [[ ! -f $0 ]] || ! command -v sudo >/dev/null; then
    ui_leave
    echo "$NAME needs root rights" >&2
    exit 1
  fi
  confirm 'Root rights required' Continue Cancel || { ui_leave; exit 1; }
  ui_leave
  rm -rf "$TMP"
  trap - EXIT
  exec sudo -- bash "$0" "$@"
}

# steps ------------------------------------------------------------

# step name function [usual seconds]   With seconds on every step the time left is shown
step() { STEPS+=("$1") RUN+=("$2") TIME+=("${3:-0}") STATE+=('wait') TOOK+=(0); }
clear_steps() { STEPS=() RUN=() TIME=() STATE=() TOOK=() FAILED=-1; }

# For use inside a step
fail() { echo "$1" >"$TMP/cause"; echo "$1"; exit 1; }
progress() { echo "$1 $2" >"$TMP/progress.new" && mv "$TMP/progress.new" "$TMP/progress"; }
# undo command...   Notes how to take a change back. backup file does it for a file before it changes.
# $UNDO.new holds the changes since the last complete run, $UNDO all changes since the first one.
undo() {
  local line
  printf -v line '%q ' "$@"
  noted "$UNDO.new" "$line" || (umask 077 && echo "$line" >>"$UNDO.new")
}
noted() { [[ -f $1 ]] && grep -qxF -- "$2" "$1"; }
backup() {
  local file=$1 copy created first later
  [[ -L $file ]] && file=$(readlink -f -- "$file")
  printf -v created '%q ' rm -f -- "$file"
  printf -v first '%q ' mv -f -- "$file.before-setup" "$file"
  printf -v later '%q ' mv -f -- "$file.before-run" "$file"
  if noted "$UNDO.new" "$created" || noted "$UNDO.new" "$first" || noted "$UNDO.new" "$later"; then return 0; fi
  if [[ ! -e $file ]]; then undo rm -f -- "$file"; return 0; fi
  copy=$file.before-setup
  if noted "$UNDO" "$created" || noted "$UNDO" "$first"; then copy=$file.before-run; rm -f -- "$copy"; fi
  if [[ ! -e $copy ]]; then cp -a -- "$file" "$copy.tmp"; mv -f -- "$copy.tmp" "$copy"; fi
  undo mv -f -- "$copy" "$file"
}
download() {
  local total pid
  total=$(curl -fsSLI --retry 2 -- "$1" | tr -d '\r' | awk 'tolower($1) == "content-length:" {n = $2} END {print n + 0}') || fail 'Download failed'
  curl -fsSL --retry 2 -o "$2" -- "$1" &
  pid=$!
  while kill -0 "$pid" 2>/dev/null; do progress "$(stat -c %s -- "$2" 2>/dev/null || echo 0)" "$total"; sleep 0.2; done
  wait "$pid" || fail 'Download failed'
  [[ -z ${3:-} ]] || echo "$3  $2" | sha256sum -c --quiet || fail 'Download is damaged'
}
take_back() {
  local lines=() rest=() i
  [[ -f $1 ]] || return 0
  mapfile -t lines <"$1"
  for ((i = ${#lines[@]} - 1; i >= 0; i--)); do
    echo "${lines[i]}"
    eval "${lines[i]}" || rest=("${lines[i]}" "${rest[@]}")
  done
  if ((${#rest[@]})); then printf '%s\n' "${rest[@]}" >"$1"; return 1; fi
  rm -f -- "$1"
}
# Takes back everything since the first run, for Remove
run_undo() {
  local bad=0
  take_back "$UNDO.new" || bad=1
  take_back "$UNDO" || bad=1
  ((!bad)) || fail 'Not everything could be undone'
}
undo_last() { take_back "$UNDO.new" || fail 'Not everything could be undone'; }
# After a complete run its changes join the list for Remove, and copies that only served this run go
keep_undo() {
  local line words
  [[ -f $UNDO.new ]] || return 0
  while IFS= read -r line; do
    eval "words=($line)"
    if [[ ${words[0]} == mv && ${words[3]:-} == *.before-run ]]; then rm -f -- "${words[3]}"
    elif ! noted "$UNDO" "$line"; then (umask 077 && echo "$line" >>"$UNDO"); fi
  done <"$UNDO.new"
  rm -f -- "$UNDO.new"
}

bar() {
  local width=$(($3 - 6)) full percent
  full=$(($1 * width / $2)) percent=$(($1 * 100 / $2))
  full=$((full > width ? width : full)) percent=$((percent > 100 ? 100 : percent))
  rep "$FULL" "$full"; local done=$REPLY
  rep "$EMPTY" $((width - full))
  printf -v REPLY '%s%s%s%s%s  %s%3d%%%s' "$A" "$done" "$N$D" "$REPLY" "$N" "$B" "$percent" "$N"
}

draw_total() {
  local i now=0 all=0 left=0 weight known=1 n=${#STEPS[@]} cur=0 side=''
  for i in "${!STEPS[@]}"; do
    weight=${TIME[i]}
    ((weight)) || { known=0; weight=10; }
    all=$((all + weight * 100))
    case ${STATE[i]} in
      ok) now=$((now + weight * 100)) cur=$i ;;
      busy)
        cur=$i
        if ((TOOK[i] < weight)); then now=$((now + TOOK[i] * 100)) left=$((left + weight - TOOK[i])); else now=$((now + weight * 95)); fi
        ;;
      *) left=$((left + weight)) ;;
    esac
  done
  if ((known && left)); then clock "$left"; side="${D}about $REPLY left$N"; fi
  plain "$side"
  fit "${D}Step $((cur + 1)) of $n$N" $((AW - ${#REPLY}))
  AREA+=("$REPLY$side")
  bar "$now" "$all" "$AW"
  AREA+=("$REPLY" '')
}

draw_steps() {
  local i k cur=0 n=${#STEPS[@]} last from=0 room width=$((AW - 4)) line=() lines text speed
  for i in "${!STEPS[@]}"; do [[ ${STATE[i]} == @(busy|bad) ]] && cur=$i; done
  last=$n
  room=$((ROWS - 1 - ${#OUT[@]} - ${#AREA[@]} - 2 - $2))
  ((room < 2)) && room=2
  if ((last > room)); then
    from=$((cur - room / 2)) from=$((from > last - room ? last - room : from)) from=$((from < 0 ? 0 : from)) last=$((from + room))
  fi
  L=()
  for ((i = from; i < last; i++)); do
    case ${STATE[i]} in
      ok) clock "${TOOK[i]}"; text=$REPLY; fit "${STEPS[i]}" $((width - 2 - ${#text})); L+=("$G$OK$N $REPLY$D$text$N") ;;
      wait) L+=("$D$DOT ${STEPS[i]}$N") ;;
      bad) fit "${STEPS[i]}" $((width - 8)); L+=("$B$R$BAD $REPLY$N${R}failed$N") ;;
      busy)
        clock "${TOOK[i]}"; text=$REPLY
        fit "${STEPS[i]}" $((width - 2 - ${#text}))
        fill "$ROW" "$B$A${SPIN[TICK % ${#SPIN[@]}]} $REPLY$text$N" "$width"
        L+=("$REPLY")
        lines=()
        if [[ -s $TMP/progress ]] && read -r -a line <"$TMP/progress" && ((${line[1]:-0} > 0)); then
          bar "${line[0]}" "${line[1]}" $((width - 4)); lines+=("$REPLY")
          size "${line[0]}"; text=$REPLY; size "${line[1]}"; text+=" of $REPLY"
          speed=$((TOOK[i] ? line[0] / TOOK[i] : 0))
          if ((speed)); then size "$speed"; text+="   $REPLY/s"; clock $(((line[1] - line[0]) / speed)); text+="   $REPLY left"; fi
          lines+=("$D$text$N")
        else
          mapfile -t line < <(tail -n 3 "$TMP/step" 2>/dev/null)
          for text in "${line[@]}"; do text=${text%$'\r'}; plain "${text##*$'\r'}"; lines+=("$D${REPLY//[[:cntrl:]]/ }$N"); done
        fi
        for k in 0 1 2; do L+=("  $D$V$N ${lines[k]:-}"); done
        ;;
    esac
  done
  box "$1" "$D"
}

draw_error() {
  local line lines count=$((ROWS - ${#OUT[@]} - ${#AREA[@]} - 14))
  count=$((count > 3 ? 3 : count < 1 ? 1 : count))
  mapfile -t lines < <(grep -vxF -- "$CAUSE" "$TMP/step" | tail -n "$count")
  L=()
  ((ROWS > 26)) && L+=('')
  for line in "${lines[@]}"; do plain "${line%$'\r'}"; L+=("$D$V ${REPLY//[[:cntrl:]]/ }$N"); done
  L+=('' "${D}Log$N   $A$LOG$N" '')
}

# A step gets its own Bash with all functions and values. In a subshell Bash would ignore set -e
# as soon as somebody calls run_all with && or ||, and a failed step would count as done.
write_step() {
  local name
  {
    echo 'shopt -s extglob'
    for name in $(compgen -v); do
      case $name in _ | name | BASH* | COMP_* | DIRSTACK | EPOCH* | EUID | FUNCNAME | GROUPS | LINENO | PIPESTATUS | PPID | RANDOM | SECONDS | SHELLOPTS | SRANDOM | UID) continue ;; esac
      declare -p "$name" 2>/dev/null || true
    done
    declare -f
    echo 'set -Eeuo pipefail'
    echo "trap 'echo \"Failed: \$BASH_COMMAND\"' ERR"
    printf '%q\n' "$1"
  } >"$TMP/run"
}

# Runs every step that is not done. Status 1 on failure, FAILED is the index.
run_steps() {
  local i rc begin lines
  FAILED=-1 CAUSE='' PAGES=()
  # Undo runs what is in this file, so nobody else may have written it
  for lines in "$UNDO" "$UNDO.new"; do
    if [[ -L $lines || -e $lines && ! -O $lines || -n $(find "$lines" -perm /022 2>/dev/null) ]]; then ui_leave; echo "$lines can be changed by others. Check and delete it" >&2; exit 1; fi
  done
  if ! { mkdir -p "$(dirname "$LOG")" && touch "$LOG" && chmod 600 "$LOG"; } 2>/dev/null; then ui_leave; echo "$NAME cannot write $LOG" >&2; exit 1; fi
  for i in "${!STEPS[@]}"; do
    [[ ${STATE[i]} == ok ]] && continue
    STATE[i]=busy TOOK[i]=0 begin=$SECONDS
    : >"$TMP/step"
    rm -f "$TMP/progress" "$TMP/cause"
    write_step "${RUN[i]}"
    ((LIVE)) || echo "[$((i + 1))/${#STEPS[@]}] ${STEPS[i]}"
    set -m
    bash "$TMP/run" >"$TMP/step" 2>&1 </dev/null 3<&- &
    PID=$!
    set +m
    while kill -0 "$PID" 2>/dev/null; do
      TOOK[i]=$((SECONDS - begin))
      if ((LIVE)); then
        begin
        ((${#STEPS[@]} > 4)) && draw_total
        draw_steps "$1" 3
        show
        TICK=$((TICK + 1))
      fi
      sleep 0.1
    done
    wait "$PID" && rc=0 || rc=$?
    PID='' TOOK[i]=$((SECONDS - begin))
    { printf '\n[%(%F %T)T] %s\n' -1 "${STEPS[i]}"; cat "$TMP/step"; } >>"$LOG"
    if ((rc)); then
      STATE[i]=bad FAILED=$i CAUSE=$(cat "$TMP/cause" 2>/dev/null || echo "Stopped with code $rc")
      if ((!LIVE)); then tail -n 5 "$TMP/step" >&2; echo "      failed: $CAUSE   Log: $LOG" >&2; fi
      return 1
    fi
    STATE[i]=ok
    if ((!LIVE)); then clock "${TOOK[i]}"; echo "      ok $REPLY"; fi
  done
  return 0
}

# run_all title   Runs the steps and asks what to do after a failure.
# Status 0 done, 1 kept for later, 2 undone. Undo takes back this run, not an earlier complete one.
run_all() {
  local pos undoing=0
  until run_steps "$1"; do
    ((LIVE)) || return 1
    pos=0
    flush
    while :; do
      begin
      draw_steps "$1" 15
      AREA+=('')
      draw_error
      entries "$pos" $((AW - 4)) 'Try again' 'Keep and continue later' 'Undo changes'
      ((ROWS > 26)) && L+=('')
      box "$R${STEPS[FAILED]}   $CAUSE$N" "$R"
      keys "$UD" Select Enter OK
      show; key
      case $KEY in up) pos=$(((pos + 2) % 3)) ;; down) pos=$(((pos + 1) % 3)) ;; enter) break ;; esac
    done
    case $pos in
      0) STATE[FAILED]='wait' ;;
      1) return 1 ;;
      2) clear_steps; step 'Undo changes' undo_last; undoing=1 ;;
    esac
  done
  ((undoing)) && return 2
  keep_undo
}

took() { local i sum=0; for i in "${TOOK[@]}"; do sum=$((sum + i)); done; clock "$sum"; }

# result ok|warn text   Shows FACTS until Enter and leaves them in the normal terminal
result() {
  local color=$FG tone=$G mark=$OK line
  [[ $1 == ok ]] || color=$FY tone=$Y mark='!'
  PAGES=()
  if ((LIVE)); then
    flush
    while :; do
      begin
      banner "$color" "$mark $2"
      if ((${#FACTS[@]})); then AREA+=('') L=("${FACTS[@]}"); box Result "$D"; fi
      keys Enter Close
      show; key
      [[ $KEY == @(enter|esc) ]] && break
    done
    ui_leave
  else mark=$([[ $1 == ok ]] && echo OK || echo Note)
  fi
  printf '\n %s%s %s%s\n\n' "$tone" "$mark" "$2" "$N"
  for line in "${FACTS[@]}"; do printf ' %s\n' "$line"; done
  ((${#FACTS[@]})) && echo
  FACTS=()
  return 0
}
