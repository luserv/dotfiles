#!/usr/bin/env bash
# Workspace-change notification (dunst, pango markup):
#   title: "Workspace N"
#   body : one dot per workspace (active = big blue, occupied = white, empty = dim)
#          followed by the apps living in each occupied workspace.
ACCENT="#89b4fa"; TEXT="#cdd6f4"; DIM="#585b70"; MUTED="#9399b2"

esc() { local s=$1; s=${s//&/&amp;}; s=${s//</&lt;}; echo "${s//>/&gt;}"; }

active=$(wmctrl -d | awk '$2=="*"{print $1}')
total=$(wmctrl -d | wc -l)

# desk -> "App · App · App" (unique, in window order, max 3 then +N)
declare -A apps
declare -A seen
while read -r _ desk cls _; do
  [ "$desk" -ge 0 ] 2>/dev/null || continue
  name=${cls##*.}; name=${name%%-browser}
  name=${name^}
  key="$desk|$name"
  [ -n "${seen[$key]:-}" ] && continue
  seen[$key]=1
  apps[$desk]+="$name"$'\n'
done < <(wmctrl -lx)

dots=""
lines=""
for ((i = 0; i < total; i++)); do
  if [ "$i" = "$active" ]; then
    dots+="<span foreground='$ACCENT' size='x-large'>●</span>  "
  elif [ -n "${apps[$i]:-}" ]; then
    dots+="<span foreground='$TEXT'>●</span>  "
  else
    dots+="<span foreground='$DIM'>○</span>  "
  fi
  list=${apps[$i]:-}
  if [ -n "$list" ]; then
    mapfile -t arr <<<"${list%$'\n'}"
    shown=("${arr[@]:0:3}")
    out=$(printf '%s · ' "${shown[@]}"); out=${out% · }
    [ "${#arr[@]}" -gt 3 ] && out+=" <span foreground='$MUTED'>+$(( ${#arr[@]} - 3 ))</span>"
    if [ "$i" = "$active" ]; then
      lines+=$'\n'"<span foreground='$ACCENT'><b>$((i + 1))</b></span>  $(esc "$out")"
    else
      lines+=$'\n'"<span foreground='$MUTED'>$((i + 1))</span>  <span foreground='$MUTED'>$(esc "$out")</span>"
    fi
  elif [ "$i" = "$active" ]; then
    lines+=$'\n'"<span foreground='$ACCENT'><b>$((i + 1))</b></span>  <span foreground='$DIM'>empty</span>"
  fi
done

notify-send -t 2500 -u normal \
  -h string:x-dunst-stack-tag:ws \
  -h string:x-canonical-private-synchronous:ws \
  "Workspace $((active + 1))" "${dots% }${lines}"
