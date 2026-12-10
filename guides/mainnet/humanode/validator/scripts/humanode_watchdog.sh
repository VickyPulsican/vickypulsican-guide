#!/bin/bash
# Humanode watchdog: restarts humanode-peer with the command the Launcher used.
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/mainnet/humanode/validator
# Settings: /root/humanode_monitor.env (BOT_TOKEN, CHAT_ID, NODE_NAME, DATA_MOUNT)
# Cron: * * * * * /root/humanode_watchdog.sh >/dev/null 2>&1

ENV_FILE="${ENV_FILE:-/root/humanode_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
NODE_NAME="${NODE_NAME:-Humanode}"
DATA_MOUNT="${DATA_MOUNT:-}"
CMD_FILE="/root/.humanode_cmd"
CWD_FILE="/root/.humanode_cwd"
LOG="/root/humanode-node.log"
MAINT="/root/.humanode_maintenance"
P="humanode-peer --base-path"

send() { [ -n "$BOT_TOKEN" ] && curl -s -m 15 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -d chat_id="$CHAT_ID" --data-urlencode text="$1" >/dev/null; }

PID=$(pgrep -f "$P" | head -n1)

# Node is running: save its command line and working folder
if [ -n "$PID" ]; then
  tr '\0' '\n' < /proc/$PID/cmdline > "$CMD_FILE"
  readlink /proc/$PID/cwd > "$CWD_FILE"
  # empty the log when it passes 500 MB
  [ -f "$LOG" ] && [ "$(stat -c%s "$LOG")" -gt 524288000 ] && : > "$LOG"
  exit 0
fi

# Paused for bioauth / maintenance
[ -f "$MAINT" ] && exit 0

# Nothing saved yet
[ -s "$CMD_FILE" ] || { send "⚠️ $NODE_NAME watchdog: saved command missing, start the node from the Launcher"; exit 1; }

# Wait for the data disk
if [ -n "$DATA_MOUNT" ] && ! mountpoint -q "$DATA_MOUNT"; then
  send "⚠️ $NODE_NAME watchdog: $DATA_MOUNT not mounted, node not started"
  exit 1
fi

# Start the node again
mapfile -t CMD < "$CMD_FILE"
cd "$(cat "$CWD_FILE" 2>/dev/null || echo /root)"
setsid nohup "${CMD[@]}" >> "$LOG" 2>&1 < /dev/null &
sleep 20
if pgrep -f "$P" >/dev/null; then
  send "🔄 $NODE_NAME: node was DOWN - watchdog restarted it automatically"
else
  send "❌ $NODE_NAME: watchdog restart FAILED - check $LOG"
fi
