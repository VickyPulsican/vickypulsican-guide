#!/bin/bash
# Worrell testnet-2 validator monitor -> Telegram. The bot Vicky_Pulsican runs on its own node, made public.
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/testnet/worrell/testnet-2-validator
# All settings live in /root/worrell_monitor.env (no secrets in this script).
# Cron: */5 * * * * /root/worrell_monitor.sh >> /var/log/worrell_monitor.log 2>&1

ENV_FILE="${ENV_FILE:-/root/worrell_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
: "${BOT_TOKEN:?set BOT_TOKEN in $ENV_FILE}"
: "${CHAT_ID:?set CHAT_ID in $ENV_FILE}"
: "${VALOPER:?set VALOPER (worrellvaloper1...) in $ENV_FILE}"
HOME_DIR="${HOME_DIR:-/root/.worrell}"
BIN="${BIN:-/root/go/bin/worrelld}"
LOCAL_RPC="${LOCAL_RPC:-http://127.0.0.1:26657}"
REMOTE_RPC="${REMOTE_RPC:-https://worrell-testnet2-api.bonynode.online}"   # REST API (LCD)
SERVICE="${SERVICE:-worrelld}"
MONIKER=$(grep -m1 '^moniker' $HOME_DIR/config/config.toml | cut -d'"' -f2)

send_msg() {
  curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
    -d chat_id="${CHAT_ID}" -d parse_mode="HTML" \
    --data-urlencode text="$1" >/dev/null
}

# Genesis se pehle chup rahe (test ke liye: FORCE=1 bash script)
GEN_TS=$(date -d "$(jq -r .genesis_time $HOME_DIR/config/genesis.json)" +%s 2>/dev/null || echo 0)
if [ "$(date +%s)" -lt "$GEN_TS" ] && [ -z "$FORCE" ]; then exit 0; fi

SERVICE_STATUS=$(systemctl is-active $SERVICE)
PID=$(systemctl show -p MainPID --value $SERVICE)
if [[ "$PID" != "0" ]]; then UPTIME=$(ps -o etime= -p "$PID" | xargs); else UPTIME="N/A"; fi

LOCAL_STATUS=$(curl -s --max-time 5 "$LOCAL_RPC/status")
PEERS=$(curl -s --max-time 5 "$LOCAL_RPC/net_info" | jq -r '.result.n_peers // "0"')
LOCAL_HEIGHT=$(echo "$LOCAL_STATUS" | jq -r '.result.sync_info.latest_block_height // "0"')
CATCHING_UP=$(echo "$LOCAL_STATUS" | jq -r '.result.sync_info.catching_up')
LOCAL_HEIGHT=${LOCAL_HEIGHT:-0}; PEERS=${PEERS:-0}

REMOTE_HEIGHT="N/A"; REMAINING="N/A"
if [ -n "$REMOTE_RPC" ]; then
  REMOTE_HEIGHT=$(curl -s --max-time 8 "$REMOTE_RPC/cosmos/base/tendermint/v1beta1/blocks/latest" | jq -r '.block.header.height // "0"')
  if [[ "$LOCAL_HEIGHT" =~ ^[0-9]+$ && "$REMOTE_HEIGHT" =~ ^[0-9]+$ ]]; then REMAINING=$((REMOTE_HEIGHT-LOCAL_HEIGHT)); fi
fi

VAL_STATUS="N/A"; MISSED="N/A"
if [[ "$LOCAL_HEIGHT" =~ ^[0-9]+$ ]] && [ "$LOCAL_HEIGHT" -gt 0 ]; then
  VAL_STATUS=$(timeout 10 $BIN --home $HOME_DIR q staking validator $VALOPER --node $LOCAL_RPC -o json 2>/dev/null | jq -r 'if .validator then (.validator.status + (if .validator.jailed then " (JAILED)" else "" end)) else (.status + (if .jailed then " (JAILED)" else "" end)) end' 2>/dev/null)
  CONS=$(timeout 10 $BIN --home $HOME_DIR comet show-address 2>/dev/null)
  MISSED=$(timeout 10 $BIN --home $HOME_DIR q slashing signing-info "$CONS" --node $LOCAL_RPC -o json 2>/dev/null | jq -r '.val_signing_info.missed_blocks_counter // .missed_blocks_counter // "0"' 2>/dev/null)
fi
[ -z "$VAL_STATUS" ] && VAL_STATUS="N/A"; [ -z "$MISSED" ] && MISSED="N/A"
STAKE="N/A"; VP="N/A"; COMM="N/A"
if [[ "$LOCAL_HEIGHT" =~ ^[0-9]+$ ]] && [ "$LOCAL_HEIGHT" -gt 0 ]; then
  VJSON=$(timeout 10 $BIN --home $HOME_DIR q staking validator $VALOPER --node $LOCAL_RPC -o json 2>/dev/null)
  TOK=$(echo "$VJSON" | jq -r '(.validator.tokens // .tokens) // empty' 2>/dev/null)
  CR=$(echo "$VJSON" | jq -r '(.validator.commission.commission_rates.rate // .commission.commission_rates.rate) // empty' 2>/dev/null)
  BONDED=$(timeout 10 $BIN --home $HOME_DIR q staking pool --node $LOCAL_RPC -o json 2>/dev/null | jq -r '(.pool.bonded_tokens // .bonded_tokens) // empty' 2>/dev/null)
  if [[ "$TOK" =~ ^[0-9]+$ ]]; then
    STAKE=$(awk -v t="$TOK" 'BEGIN{printf "%.2f WORRELL", t/1000000}')
    if [[ "$BONDED" =~ ^[0-9]+$ ]] && [ "$BONDED" -gt 0 ]; then VP=$(awk -v t="$TOK" -v b="$BONDED" 'BEGIN{printf "%.2f%%", t*100/b}'); fi
  fi
  if [[ "$CR" =~ ^[0-9.]+$ ]]; then COMM=$(awk -v c="$CR" 'BEGIN{printf "%.0f%%", c*100}'); fi
fi

RAM=$(free -m | awk '/Mem:/ {printf "%.1f%%", $3/$2*100}')
CPU=$(top -bn1 | awk -F',' '/Cpu/ {print 100-$4}' | awk '{printf "%.1f%%",$1}')
DISK=$(df -h "$HOME_DIR" | awk 'NR==2 {print $5}')
VERSION=$($BIN version 2>/dev/null | head -1)

if [ "$SERVICE_STATUS" = "active" ]; then STATUS="✅ Active"; else STATUS="❌ Down"; fi
if [ "$LOCAL_HEIGHT" = "0" ]; then SYNC="⏳ Waiting / no blocks yet"
elif [ "$CATCHING_UP" = "false" ]; then SYNC="✅ Synced"
else SYNC="⚠️ Catching Up"; fi

MSG="🔵 <b>Worrell TESTNET-2 Monitor</b>

<b>Status:</b> $STATUS
<b>Sync:</b> $SYNC

<b>Local Height:</b> $LOCAL_HEIGHT
<b>Remote Height:</b> $REMOTE_HEIGHT
<b>Remaining:</b> $REMAINING
<b>RPC:</b> $LOCAL_RPC

<b>Validator:</b> $VAL_STATUS
<b>Missed Blocks:</b> $MISSED
<b>Staked:</b> $STAKE
<b>Voting Power:</b> $VP
<b>Commission:</b> $COMM
<b>Peers:</b> $PEERS

<b>RAM:</b> $RAM
<b>CPU:</b> $CPU
<b>Disk:</b> $DISK

<b>Uptime:</b> $UPTIME

<b>Moniker:</b> $MONIKER
<b>Version:</b> $VERSION"

send_msg "$MSG"
