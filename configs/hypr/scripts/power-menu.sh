#!/bin/bash
# ════════════════════════════════════════════════
# POWER MENU - Ghost in the Shell // Cyber
# ════════════════════════════════════════════════

entries="  LOCK\n  LOGOUT\n  SUSPEND\n⏻  REBOOT\n⏼  SHUTDOWN"

selected=$(echo -e "$entries" | wofi --show dmenu \
    --prompt "// SYSTEM" \
    --width 220 \
    --height 280 \
    --cache-file /dev/null \
    --insensitive)

case $selected in
    *"LOCK")
        hyprlock
        ;;
    *"LOGOUT")
        hyprctl dispatch exit
        ;;
    *"SUSPEND")
        systemctl suspend
        ;;
    *"REBOOT")
        systemctl reboot
        ;;
    *"SHUTDOWN")
        systemctl poweroff
        ;;
esac
