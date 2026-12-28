#!/usr/bin/env bash
WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
INTERVAL_SECONDS=300  # 5 minutes (change to whatever you want)

# Wait until hyprpaper is running
while ! pgrep -x hyprpaper >/dev/null; do
  sleep 1
done

while true; do
  if [ -d "$WALLPAPER_DIR" ]; then
    mapfile -t IMAGES < <(find "$WALLPAPER_DIR" -maxdepth 2 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort)
    for img in "${IMAGES[@]}"; do
      hyprctl hyprpaper preload "$img" >/dev/null 2>&1
      hyprctl hyprpaper wallpaper ",$img" >/dev/null 2>&1
      hyprctl hyprpaper unload unused >/dev/null 2>&1
      sleep "$INTERVAL_SECONDS"
    done
  fi
  sleep 5
done
