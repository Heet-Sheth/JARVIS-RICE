#!/usr/bin/env bash
# Toggle mic once via WirePlumber
wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

# Read the resulting state once
STATE=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)
LED="/sys/class/leds/hda::micmute/brightness"

if echo "$STATE" | grep -q MUTED; then
    [ -w "$LED" ] && echo 1 > "$LED"
else
    [ -w "$LED" ] && echo 0 > "$LED"
fi
