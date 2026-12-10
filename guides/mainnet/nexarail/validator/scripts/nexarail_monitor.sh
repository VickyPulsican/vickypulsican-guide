#!/bin/bash
# NexaRail validator monitor -> Telegram. The bot Vicky_Pulsican runs on its own node, made public.
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/mainnet/nexarail/validator
# All settings live in /root/nexarail_monitor.env (no secrets in this script).
# Cron: */5 * * * * /root/nexarail_monitor.sh >> /var/log/nexarail_monitor.log 2>&1

ENV_FILE="${ENV_FILE:-/root/nexarail_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
: "${BOT_TOKEN:?set BOT_TOKEN in $ENV_FILE}"
: "${CHAT_ID:?set CHAT_ID in $ENV_FILE}"
: "${VALOPER:?set VALOPER (nxrvaloper1...) in $ENV_FILE}"
: "${WALLET:?set WALLET (nxr1...) in $ENV_FILE}"
LOCAL_RPC="${LOCAL_RPC:-http://127.0.0.1:26657}"
REMOTE_RPC="${REMOTE_RPC:-https://m-nexarail.rpc.utsa.tech}"
REST_API="${REST_API:-https://m-nexarail.api.utsa.tech}"
SERVICE="${SERVICE:-nexaraild}"
HOME_DIR="${HOME_DIR:-/root/.nexarail}"
BIN="${BIN:-/root/go/bin/nexaraild}"
MONIKER="${MONIKER:-$(grep -m1 '^moniker' $HOME_DIR/config/config.toml | cut -d'"' -f2)}"

send_msg() {
  curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
    -d chat_id="${CHAT_ID}" \
    -d parse_mode="HTML" \
    --data-urlencode text="$1" >/dev/null
}

# Service
SERVICE_STATUS=$(systemctl is-active $SERVICE)
PID=$(systemctl show -p MainPID --value $SERVICE)
if [[ "$PID" != "0" ]]; then
    UPTIME=$(ps -o etime= -p "$PID" | xargs)
else
    UPTIME="N/A"
fi

# VPS uptime
VPS_UPTIME=$(uptime -p)

# Sync info
LOCAL_STATUS=$(curl -s --max-time 5 "$LOCAL_RPC/status")
REMOTE_STATUS=$(curl -s --max-time 8 "$REMOTE_RPC/status")
LOCAL_HEIGHT=$(echo "$LOCAL_STATUS" | jq -r '.result.sync_info.latest_block_height // "0"')
REMOTE_HEIGHT=$(echo "$REMOTE_STATUS" | jq -r '.result.sync_info.latest_block_height // "0"')
CATCHING_UP=$(echo "$LOCAL_STATUS" | jq -r '.result.sync_info.catching_up')
LAST_BLOCK_TIME=$(echo "$LOCAL_STATUS" | jq -r '.result.sync_info.latest_block_time // "N/A"' | awk -F'T' '{print $2}' | cut -c1-8)

if [[ "$LOCAL_HEIGHT" =~ ^[0-9]+$ && "$REMOTE_HEIGHT" =~ ^[0-9]+$ ]]; then
    REMAINING=$((REMOTE_HEIGHT - LOCAL_HEIGHT))
else
    REMAINING="Unknown"
fi

# Peers
PEERS=$(curl -s --max-time 5 "$LOCAL_RPC/net_info" | jq -r '.result.n_peers // "0"')

# System resources
RAM_USED=$(free -m | awk '/Mem:/ {printf "%.1fGB", $3/1024}')
RAM_TOTAL=$(free -m | awk '/Mem:/ {printf "%.1fGB", $2/1024}')
RAM_PCT=$(free -m | awk '/Mem:/ {printf "%.1f%%", $3/$2*100}')
CPU_LOAD=$(cat /proc/loadavg | awk '{print $1", "$2", "$3}')
ROOT_DISK=$(df -h / | awk 'NR==2 {print $3"/"$2" ("$5")"}')
DATA_DISK=$(df -h "$HOME_DIR" | awk 'NR==2 {print $3"/"$2" ("$5")"}' 2>/dev/null || echo "N/A")

# Version
VERSION=$($BIN version 2>&1 | grep Tendermint | awk '{print "v"$2}')

# Validator info
VALIDATOR_INFO=$($BIN q staking validator $VALOPER --node $LOCAL_RPC -o json 2>/dev/null)
JAILED=$(echo "$VALIDATOR_INFO" | jq -r '.jailed // "N/A"')
TOKENS=$(echo "$VALIDATOR_INFO" | jq -r '.tokens // "0"')
TOKENS_NXRL=$(awk "BEGIN {printf \"%.2f\", ${TOKENS:-0}/1000000}")
VAL_STATUS=$(echo "$VALIDATOR_INFO" | jq -r '.status // "N/A"')
COMMISSION_RATE=$(echo "$VALIDATOR_INFO" | jq -r '.commission.commission_rates.rate // "0"' | awk '{printf "%.0f%%", $1*100}')

# Signing info
VAL_PUBKEY=$($BIN tendermint show-validator --home $HOME_DIR 2>/dev/null)
SIGNING_INFO=$($BIN q slashing signing-info "$VAL_PUBKEY" --node $LOCAL_RPC -o json 2>/dev/null)
MISSED=$(echo "$SIGNING_INFO" | jq -r '.missed_blocks_counter // "N/A"')

# Rewards + Commission via REST API
REWARDS_RAW=$(curl -s --max-time 8 "$REST_API/cosmos/distribution/v1beta1/delegators/$WALLET/rewards" | jq -r '.total[0].amount // "0"')
REWARDS_NXRL=$(awk "BEGIN {printf \"%.2f\", ${REWARDS_RAW%.*}/1000000}" 2>/dev/null || echo "N/A")

COMMISSION_RAW=$(curl -s --max-time 8 "$REST_API/cosmos/distribution/v1beta1/validators/$VALOPER/commission" | jq -r '.commission.commission[0].amount // "0"')
COMMISSION_NXRL=$(awk "BEGIN {printf \"%.2f\", ${COMMISSION_RAW%.*}/1000000}" 2>/dev/null || echo "N/A")

# Wallet balance
BALANCE_JSON=$($BIN q bank balances $WALLET --node $LOCAL_RPC -o json 2>/dev/null)
BALANCE_RAW=$(echo "$BALANCE_JSON" | jq -r '.balances[] | select(.denom=="unxrl") | .amount' 2>/dev/null)
BALANCE_NXRL=$(awk "BEGIN {printf \"%.2f\", ${BALANCE_RAW:-0}/1000000}")

# Status icons
if [ "$SERVICE_STATUS" = "active" ]; then
    SVC_ICON="✅ Running"
else
    SVC_ICON="❌ Down"
fi

if [ "$CATCHING_UP" = "false" ]; then
    SYNC_ICON="✅ Fully Synced"
else
    SYNC_ICON="⚠️ Catching Up"
fi

if [ "$VAL_STATUS" = "BOND_STATUS_BONDED" ]; then
    VAL_ICON="✅ Active (Bonded)"
elif [ "$JAILED" = "true" ]; then
    VAL_ICON="🚨 JAILED!"
else
    VAL_ICON="⚠️ Unbonding"
fi

if [[ "$MISSED" =~ ^[0-9]+$ && "$MISSED" -gt 50 ]]; then
    MISSED_DISPLAY="⚠️ $MISSED / 10000"
elif [[ "$MISSED" =~ ^[0-9]+$ ]]; then
    MISSED_DISPLAY="✅ $MISSED / 10000"
else
    MISSED_DISPLAY="❓ N/A"
fi

MSG="🟠 <b>NexaRail Validator Stats</b>

🟢 <b>NODE &amp; VALIDATOR</b>
━━━━━━━━━━━━━━━━━━━━
Node Process:      $SVC_ICON
Sync Status:       $SYNC_ICON
Validator:         $VAL_ICON

🏛️ <b>STAKING</b>
━━━━━━━━━━━━━━━━━━━━
Total Staked:      $TOKENS_NXRL NXRL
Commission Rate:   $COMMISSION_RATE
Missed Blocks:     $MISSED_DISPLAY
Peers:             $PEERS

💰 <b>REWARDS</b>
━━━━━━━━━━━━━━━━━━━━
Outstanding Reward: $REWARDS_NXRL NXRL
Commission Earned:  $COMMISSION_NXRL NXRL
Wallet Balance:     $BALANCE_NXRL NXRL

⛓️ <b>BLOCK INFO</b>
━━━━━━━━━━━━━━━━━━━━
Chain Block:       $REMOTE_HEIGHT
Node Block:        $LOCAL_HEIGHT
Blocks Behind:     $REMAINING
RPC:               $LOCAL_RPC

💻 <b>SYSTEM RESOURCES</b>
━━━━━━━━━━━━━━━━━━━━
RAM:               $RAM_USED/$RAM_TOTAL ($RAM_PCT)
CPU Load:          $CPU_LOAD
Root Disk:         $ROOT_DISK
Node Disk:         $DATA_DISK

⏰ <b>TIME &amp; UPTIME</b>
━━━━━━━━━━━━━━━━━━━━
Last Block Time:   $LAST_BLOCK_TIME UTC
VPS Uptime:        $VPS_UPTIME
Node Uptime:       $UPTIME
Version:           $VERSION

🤖 <b>Monitor by Vicky_Pulsican</b>"

send_msg "$MSG"
