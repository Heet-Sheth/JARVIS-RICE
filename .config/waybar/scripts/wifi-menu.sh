#!/usr/bin/env bash

# Rescan silently in the background
nmcli device wifi rescan >/dev/null 2>&1 || true

# Get current Wi-Fi state
STATE=$(nmcli radio wifi)
if [ "$STATE" = "enabled" ]; then
    TOGGLE="󰖪  Disable Wi-Fi"
else
    TOGGLE="󰖩  Enable Wi-Fi"
fi

SETTINGS="󰒓  Open Wi-Fi Settings"

# List available networks (unique SSIDs, signal icon)
LIST=$(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list | \
    awk -F: '!seen[$4]++ && $4 != "" {
        icon = ($1 == "*") ? "󰄬 " : "  "
        lock = ($3 != "") ? " 󰌾" : ""
        printf "%s%s (%s%%)%s\n", icon, $4, $2, lock
    }')

CHOSEN=$(printf "%s\n%s\n%s\n" "$TOGGLE" "$SETTINGS" "$LIST" | \
    wofi --dmenu --prompt "Wi-Fi" --width 340 --height 360 --insensitive)

[ -z "$CHOSEN" ] && exit 0

case "$CHOSEN" in
    *"Disable Wi-Fi"*)
        nmcli radio wifi off
        ;;
    *"Enable Wi-Fi"*)
        nmcli radio wifi on
        ;;
    *"Open Wi-Fi Settings"*)
        nm-connection-editor &
        ;;
    *)
        # Strip leading icon/spaces and trailing signal/lock info to get raw SSID
        SSID=$(echo "$CHOSEN" | sed -E 's/^[^A-Za-z0-9]+//; s/ \([0-9]+%\).*$//')
        if nmcli -t -f NAME connection show | grep -qx "$SSID"; then
            nmcli connection up "$SSID"
        else
            PASS=$(wofi --dmenu --password --prompt "Password for $SSID" --width 320 --height 60)
            [ -n "$PASS" ] && nmcli device wifi connect "$SSID" password "$PASS"
        fi
        ;;
esac
