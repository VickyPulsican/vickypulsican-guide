#!/bin/bash
# Pause / resume the Humanode watchdog while you use the Launcher (bioauth, updates).
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/mainnet/humanode/validator
# Use: humanode_bioauth_mode.sh on | off | status

MAINT="/root/.humanode_maintenance"
P="humanode-peer --base-path"

case "$1" in
  on)
    touch "$MAINT"
    echo "✔ Watchdog paused"
    if pgrep -f "$P" >/dev/null; then
      kill $(pgrep -f "$P")
      for i in $(seq 1 30); do pgrep -f "$P" >/dev/null || break; sleep 1; done
    fi
    if pgrep -f "$P" >/dev/null; then
      echo "❌ Node is still running, try again"
    else
      echo "✔ Node stopped"
      echo "👉 Now in the Launcher: Start the node -> scan QR -> face scan"
      echo "👉 When done run: $0 off"
    fi
    ;;
  off)
    if ! pgrep -f "$P" >/dev/null; then
      echo "❌ Node is not running. Start it from the Launcher first, then run 'off'"
      exit 1
    fi
    rm -f "$MAINT"
    /root/humanode_watchdog.sh
    echo "✔ Watchdog back ON (the Launcher's command is saved)"
    ;;
  status)
    [ -f "$MAINT" ] && echo "Watchdog: PAUSED (maintenance)" || echo "Watchdog: ACTIVE"
    pgrep -f "$P" >/dev/null && echo "Node: RUNNING" || echo "Node: STOPPED"
    ;;
  *) echo "Use: $0 on | off | status" ;;
esac
