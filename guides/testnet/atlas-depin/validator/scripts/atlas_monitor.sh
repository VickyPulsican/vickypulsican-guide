#!/bin/bash
# Atlas DePIN validator monitor -> Telegram. The bot Vicky_Pulsican runs on its own node, made public.
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/testnet/atlas-depin/validator
# All settings live in /root/atlas_monitor.env (no secrets in this script).
# Cron: * * * * * /root/atlas_monitor.sh >> /var/log/atlas_monitor.log 2>&1   (100-block window: check every minute)

ENV_FILE="${ENV_FILE:-/root/atlas_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
: "${BOT_TOKEN:?set BOT_TOKEN in $ENV_FILE}"
: "${CHAT_ID:?set CHAT_ID in $ENV_FILE}"
: "${VALOPER:?set VALOPER (atlvaloper1...) in $ENV_FILE}"
LOCAL_RPC="${LOCAL_RPC:-http://127.0.0.1:26657}"
REMOTE_RPC="${REMOTE_RPC:-}"
SERVICE="${SERVICE:-atlasd}"
BIN="${BIN:-/root/go/bin/atlasd}"
HOME_DIR="${HOME_DIR:-/root/.atlas}"
MONIKER="${MONIKER:-$(grep -m1 '^moniker' $HOME_DIR/config/config.toml | cut -d'"' -f2)}"

send_msg() {
  curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
    -d chat_id="${CHAT_ID}" \
    -d parse_mode="HTML" \
    --data-urlencode text="$1" >/dev/null
}

SERVICE_STATUS=$(systemctl is-active $SERVICE)

PID=$(systemctl show -p MainPID --value $SERVICE)
if [[ "$PID" != "0" ]]; then
    UPTIME=$(ps -o etime= -p "$PID" | xargs)
else
    UPTIME="N/A"
fi

LOCAL_STATUS=$(curl -s --max-time 5 "$LOCAL_RPC/status")
PEERS=$(curl -s --max-time 5 "$LOCAL_RPC/net_info" | jq -r '.result.n_peers // "0"')
LOCAL_HEIGHT=$(echo "$LOCAL_STATUS" | jq -r '.result.sync_info.latest_block_height // "0"')
CATCHING_UP=$(echo "$LOCAL_STATUS" | jq -r '.result.sync_info.catching_up')
VOTING_POWER=$(echo "$LOCAL_STATUS" | jq -r '.result.validator_info.voting_power // "0"')

if [ -n "$REMOTE_RPC" ]; then
    REMOTE_HEIGHT=$(curl -s --max-time 8 "$REMOTE_RPC/status" | jq -r '.result.sync_info.latest_block_height // "0"')
else
    REMOTE_HEIGHT="N/A"
fi

if [[ "$LOCAL_HEIGHT" =~ ^[0-9]+$ && "$REMOTE_HEIGHT" =~ ^[0-9]+$ ]]; then
    REMAINING=$((REMOTE_HEIGHT-LOCAL_HEIGHT))
else
    REMAINING="N/A"
fi

# Validator info
VAL_JSON=$($BIN q staking validator $VALOPER --node "$LOCAL_RPC" -o json 2>/dev/null)
VAL_STATUS=$(echo "$VAL_JSON" | jq -r '(.validator.status // .status) // "N/A"' | sed 's/BOND_STATUS_//')
JAILED=$(echo "$VAL_JSON" | jq -r '(.validator.jailed // .jailed) // false')
MISSED=$($BIN q slashing signing-info "$($BIN comet show-validator 2>/dev/null)" --node "$LOCAL_RPC" -o json 2>/dev/null | jq -r '(.val_signing_info.missed_blocks_counter // "0")')

[ "$JAILED" = "true" ] && JAIL_TXT="🚨 JAILED" || JAIL_TXT="✅ No"
[ "$VAL_STATUS" = "BONDED" ] && BOND_TXT="✅ Bonded" || BOND_TXT="⚠️ $VAL_STATUS"

RAM=$(free -m | awk '/Mem:/ {printf "%.1f%%", $3/$2*100}')
CPU=$(top -bn1 | awk -F',' '/Cpu/ {print 100-$4}' | awk '{printf "%.1f%%",$1}')
DISK=$(df -h "$HOME_DIR" | awk 'NR==2 {print $5}')
STORAGE=$(du -sh "$HOME_DIR" 2>/dev/null | awk '{print $1}')

VERSION=$($BIN version 2>/dev/null | head -1)

if [ "$SERVICE_STATUS" = "active" ]; then
    STATUS="✅ Active"
else
    STATUS="❌ Down"
fi

if [ "$CATCHING_UP" = "false" ]; then
    SYNC="✅ Synced"
else
    SYNC="⚠️ Catching Up"
fi

MSG="🟣 <b>Atlas DePIN Monitor</b>

<b>Status:</b> $STATUS
<b>Sync:</b> $SYNC

<b>Local Height:</b> $LOCAL_HEIGHT
<b>Remote Height:</b> $REMOTE_HEIGHT
<b>Remaining:</b> $REMAINING
<b>RPC:</b> $LOCAL_RPC

<b>Peers:</b> $PEERS

<b>Validator:</b> $BOND_TXT
<b>Jailed:</b> $JAIL_TXT
<b>Voting Power:</b> $VOTING_POWER
<b>Missed Blocks:</b> $MISSED

<b>RAM:</b> $RAM
<b>CPU:</b> $CPU
<b>Disk:</b> $DISK
<b>Node Storage:</b> $STORAGE

<b>Uptime:</b> $UPTIME

<b>Moniker:</b> $MONIKER
<b>Version:</b> $VERSION"

send_msg "$MSG"
