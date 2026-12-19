#!/usr/bin/env bash

entries=(
  Reboot
  Poweroff
  Wireless
  Reconfigure
  Exit
)

case $(printf '%s\n' "${entries[@]}" | tofi --prompt-text 'system: ') in
Exit) labwc --exit ;;
Poweroff) systemctl poweroff ;;
Reboot) systemctl reboot ;;
Reconfigure) labwc --reconfigure ;;
Wireless) iwmenu -l custom --launcher-command "tofi --prompt-text '{hint}: ' {password_flag:--hide-input=true}" ;;
esac
