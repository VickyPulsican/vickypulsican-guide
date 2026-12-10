#!/bin/bash
# Humanode node monitor -> Telegram. The bot Vicky_Pulsican runs on its own node, made public.
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/mainnet/humanode/validator
# All settings live in /root/humanode_monitor.env (no secrets in this script).
# Cron: */2 * * * * /root/humanode_monitor.sh >/dev/null 2>&1

ENV_FILE="${ENV_FILE:-/root/humanode_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
: "${BOT_TOKEN:?set BOT_TOKEN in $ENV_FILE}"
: "${CHAT_ID:?set CHAT_ID in $ENV_FILE}"
NODE_NAME="${NODE_NAME:-Humanode}"
RPC="${RPC:-http://127.0.0.1:9944}"
DATA_MOUNT="${DATA_MOUNT:-}"          # e.g. /data, empty = no disk check
DATA_DIR="${DATA_DIR:-$DATA_MOUNT}"   # folder used for the write test
STATE="${STATE:-/root/.humanode_monitor_state}"
BIOAUTH_WARN_HOURS="${BIOAUTH_WARN_HOURS:-24}"
REPEAT_MIN="${REPEAT_MIN:-10}"        # repeat critical alerts every N minutes

send() { curl -s -m 15 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -d chat_id="$CHAT_ID" --data-urlencode text="$1" >/dev/null; }
rpc() { curl -s -m 10 -H "Content-Type: application/json" \
  -d "{\"id\":1,\"jsonrpc\":\"2.0\",\"method\":\"$1\",\"params\":[]}" "$RPC"; }

LAST_BLOCK=0; LAST_HASH=""; LAST_SENT=0
[ -f "$STATE" ] && . "$STATE"
NOW=$(date +%s)
ALERTS=()

# 1. Process
pgrep -f "humanode-peer --base-path" >/dev/null || ALERTS+=("❌ humanode-peer process NOT running")

# 2. Data disk (optional)
if [ -n "$DATA_MOUNT" ]; then
  if ! mountpoint -q "$DATA_MOUNT"; then
    ALERTS+=("❌ $DATA_MOUNT NOT mounted")
  elif ! timeout 10 touch "$DATA_DIR/.monitor_test" 2>/dev/null; then
    ALERTS+=("❌ $DATA_MOUNT not writable / hung")
  fi
fi

# 3. Health + block
HEALTH=$(rpc system_health)
if [ -z "$HEALTH" ]; then
  ALERTS+=("❌ RPC not responding")
else
  PEERS=$(echo "$HEALTH" | jq -r '.result.peers // 0')
  SYNCING=$(echo "$HEALTH" | jq -r '.result.isSyncing')
  [ "$PEERS" -lt 3 ] && ALERTS+=("⚠️ Low peers: $PEERS")
  [ "$SYNCING" = "true" ] && ALERTS+=("⚠️ Node is syncing")
  HEX=$(rpc chain_getHeader | jq -r '.result.number // empty')
  if [ -n "$HEX" ]; then
    BLOCK=$((HEX))
    [ "$BLOCK" -le "$LAST_BLOCK" ] && ALERTS+=("❌ Block stuck at $BLOCK")
    LAST_BLOCK=$BLOCK
  fi
fi

# 4. Bioauth
if [ -n "$HEALTH" ]; then
  EXP=$(rpc bioauth_status | jq -r '.result.Active.expires_at // empty')
  if [ -z "$EXP" ]; then
    ALERTS+=("❌ Bioauth INACTIVE - authenticate again")
  else
    HRS=$(( (EXP - NOW*1000) / 3600000 ))
    [ "$HRS" -lt "$BIOAUTH_WARN_HOURS" ] && ALERTS+=("⏰ Bioauth expires in ${HRS}h")
  fi
fi

# 5. Send: new problem -> alert, same critical problem -> repeat, all fine again -> recovered
MSG=$(printf "%s\n" "${ALERTS[@]}")
HASH=$(echo "$MSG" | md5sum | cut -d' ' -f1)
if [ ${#ALERTS[@]} -gt 0 ]; then
  CRITICAL=$(echo "$MSG" | grep -c "❌")
  if [ "$HASH" != "$LAST_HASH" ]; then
    send "🔴 $NODE_NAME
$MSG"
    LAST_SENT=$NOW
  elif [ "$CRITICAL" -gt 0 ] && [ $((NOW - LAST_SENT)) -ge $((REPEAT_MIN*60)) ]; then
    send "🔁 STILL DOWN - $NODE_NAME
$MSG"
    LAST_SENT=$NOW
  fi
else
  [ -n "$LAST_HASH" ] && [ "$LAST_HASH" != "OK" ] && send "✅ $NODE_NAME recovered - all OK (block $LAST_BLOCK)"
  HASH="OK"; LAST_SENT=0
fi

cat > "$STATE" <<S
LAST_BLOCK=$LAST_BLOCK
LAST_HASH=$HASH
LAST_SENT=$LAST_SENT
S
