#!/usr/bin/env bash
WALL_DIR="$HOME/Pictures/Wallpapers"
INTERVAL=300  # 5 minutes

# Start hyprpaper if not already running
pgrep -x hyprpaper >/dev/null || (hyprpaper &)

# Wait briefly for hyprpaper IPC socket
for _ in $(seq 1 20); do
  hyprctl hyprpaper listactive >/dev/null 2>&1 && break
  sleep 0.25
done

mapfile -t WALLS < <(find -L "$WALL_DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
[ ${#WALLS[@]} -eq 0 ] && exit 0

idx=0
while true; do
  WP="${WALLS[$idx]}"
  hyprctl hyprpaper wallpaper ", $WP" >/dev/null 2>&1
  idx=$(( (idx + 1) % ${#WALLS[@]} ))
  sleep "$INTERVAL"
done
