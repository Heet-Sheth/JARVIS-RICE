#!/usr/bin/env bash
CHOICE=$(printf '%s\n' \
  "  Lock" \
  "  Logout" \
  "  Suspend" \
  "  Reboot" \
  "⏻  Shutdown" \
  | wofi --dmenu --prompt "Power..." --width 260 --height 245 --cache-file /dev/null)

case "$CHOICE" in
  *"Lock"*)     hyprlock ;;
  *"Logout"*)   hyprctl dispatch exit ;;
  *"Suspend"*)  systemctl suspend ;;
  *"Reboot"*)   systemctl reboot ;;
  *"Shutdown"*) systemctl poweroff ;;
esac
