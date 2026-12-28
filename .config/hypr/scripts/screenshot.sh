#!/usr/bin/env bash
PIC_DIR="$HOME/Pictures/Screenshots"
VID_DIR="$HOME/Videos/Recordings"
mkdir -p "$PIC_DIR" "$VID_DIR"

# If a recording is already running, pressing Print stops it cleanly
if pgrep -x wf-recorder >/dev/null; then
  pkill -INT -x wf-recorder
  notify-send -a "Screen Record" "Recording Saved" "Saved to $VID_DIR"
  exit 0
fi

CHOICE=$(printf '%s\n' \
  "󰆞  Screenshot — Region (Freeform)" \
  "  Screenshot — Active Window" \
  "󰹑  Screenshot — Fullscreen" \
  "  Record — Region (Freeform)" \
  "󰍹  Record — Active Window" \
  "󰑋  Record — Fullscreen" \
  | wofi --dmenu --prompt "Capture Mode..." --width 360 --height 290 --cache-file /dev/null)

[ -z "$CHOICE" ] && exit 0

get_active_window_geo() {
  hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
}

case "$CHOICE" in
  *"Screenshot — Region"*)
    grim -g "$(slurp)" - | swappy -f -
    ;;
  *"Screenshot — Active Window"*)
    sleep 0.2
    grim -g "$(get_active_window_geo)" - | swappy -f -
    ;;
  *"Screenshot — Fullscreen"*)
    sleep 0.2
    grim - | swappy -f -
    ;;
  *"Record — Region"*)
    FILE="$VID_DIR/rec-$(date +%Y%m%d-%H%M%S).mp4"
    GEO="$(slurp)"
    [ -z "$GEO" ] && exit 0
    notify-send -a "Screen Record" "Recording Started" "Press Print to stop & save"
    wf-recorder -g "$GEO" -f "$FILE" &
    ;;
  *"Record — Active Window"*)
    FILE="$VID_DIR/rec-$(date +%Y%m%d-%H%M%S).mp4"
    GEO="$(get_active_window_geo)"
    notify-send -a "Screen Record" "Recording Started" "Press Print to stop & save"
    wf-recorder -g "$GEO" -f "$FILE" &
    ;;
  *"Record — Fullscreen"*)
    FILE="$VID_DIR/rec-$(date +%Y%m%d-%H%M%S).mp4"
    notify-send -a "Screen Record" "Recording Started" "Press Print to stop & save"
    wf-recorder -f "$FILE" &
    ;;
esac
