#!/usr/bin/env bash
set -euo pipefail

pkill -x tofi && exit 0

entries=(
  'System: Reboot'
  'System: Poweroff'
  'Mode: Power Saver'
  'Mode: Balanced'
  'Network: Wireless'
  'Desktop: Reconfigure'
  'Desktop: Exit'
)

declare -A apps
for f in /usr/share/applications/*.desktop "$HOME"/.local/share/applications/*.desktop; do
  [[ -f $f ]] || continue
  name='' exec='' nodisplay='' terminal=''
  while IFS= read -r line; do
    [[ $line == \[* && $line != '[Desktop Entry]' ]] && break
    case $line in
    Name=*) [[ -z $name ]] && name=${line#Name=} ;;
    Exec=*) [[ -z $exec ]] && exec=${line#Exec=} ;;
    NoDisplay=true | Hidden=true) nodisplay=1 ;;
    Terminal=true) terminal='alacritty -e ' ;;
    esac
  done <"$f"
  [[ -n $name && -n $exec && -z $nodisplay ]] && apps[$name]=$terminal$exec
done

choice=$({
  printf '%s\n' "${entries[@]}"
  printf '%s\n' "${!apps[@]}" | sort
} | tofi --prompt-text 'run: ' || true)

case $choice in
'') ;;
'System: Reboot') systemctl reboot ;;
'System: Poweroff') systemctl poweroff ;;
'Mode: Power Saver') powerprofilesctl set power-saver ;;
'Mode: Balanced') powerprofilesctl set balanced ;;
'Network: Wireless') iwmenu -l custom --launcher-command "tofi --prompt-text '{hint}: ' {password_flag:--hide-input=true}" ;;
'Desktop: Reconfigure') labwc --reconfigure ;;
'Desktop: Exit') labwc --exit ;;
*)
  cmd=$(sed 's/ *%[a-zA-Z]//g' <<<"${apps[$choice]:-}")
  setsid -f sh -c "$cmd" >/dev/null 2>&1
  ;;
esac
