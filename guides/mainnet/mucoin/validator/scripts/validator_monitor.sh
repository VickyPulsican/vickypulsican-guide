#!/bin/bash
# Cosmos SDK validator monitor -> Telegram (sync, peers, bonded/jailed, missed blocks, stake, balance, disk).
# Guides: https://github.com/VickyPulsican/vickypulsican-guide
# All settings live in an env file (default /root/validator_monitor.env), so this script never holds secrets.
# Cron:  */5 * * * * /root/validator_monitor.sh >> /var/log/validator_monitor.log 2>&1
#
# env file example:
#   BOT_TOKEN=123456:abc            CHAT_ID=123456789
#   NAME="MyChain"                  BIN=/root/go/bin/mychaind      HOME_DIR=/root/.mychain
#   SERVICE=mychaind                LOCAL_RPC=http://127.0.0.1:26657
#   REMOTE_RPC=https://rpc.example  VALOPER=xxxvaloper1...          WALLET=xxx1...
#   DENOM=uxxx                      DECIMALS=6                      SYMBOL=XXX
#   WINDOW=10000                    MISSED_ALERT=100                LAG_ALERT=20
#   ALWAYS_REPORT=1                 (0 = message only when something is wrong)

ENV_FILE="${ENV_FILE:-/root/validator_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
: "${BOT_TOKEN:?set BOT_TOKEN in $ENV_FILE}"; : "${CHAT_ID:?set CHAT_ID in $ENV_FILE}"
: "${BIN:?set BIN}"; : "${HOME_DIR:?set HOME_DIR}"; : "${VALOPER:?set VALOPER}"
NAME="${NAME:-Validator}"; SERVICE="${SERVICE:-$(basename "$BIN")}"
LOCAL_RPC="${LOCAL_RPC:-http://127.0.0.1:26657}"; DECIMALS="${DECIMALS:-6}"; SYMBOL="${SYMBOL:-$DENOM}"
WINDOW="${WINDOW:-10000}"; MISSED_ALERT="${MISSED_ALERT:-100}"; LAG_ALERT="${LAG_ALERT:-20}"; ALWAYS_REPORT="${ALWAYS_REPORT:-1}"

send() { curl -s -m 15 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" -d chat_id="$CHAT_ID" -d parse_mode=HTML --data-urlencode text="$1" >/dev/null; }
amt() { awk -v a="${1:-0}" -v d="$DECIMALS" 'BEGIN{printf "%.2f", a/10^d}'; }
num() { [[ "$1" =~ ^[0-9]+$ ]]; }

ALERTS=""
# service + sync
SVC=$(systemctl is-active "$SERVICE" 2>/dev/null); SVC=${SVC:-unknown}; [ "$SVC" = active ] || ALERTS+="❌ service $SERVICE is $SVC\n"
ST=$(curl -s -m 5 "$LOCAL_RPC/status")
H=$(echo "$ST" | jq -r '.result.sync_info.latest_block_height // empty')
CU=$(echo "$ST" | jq -r '.result.sync_info.catching_up // empty')
[ -n "$REMOTE_RPC" ] && RH=$(curl -s -m 8 "$REMOTE_RPC/status" | jq -r '.result.sync_info.latest_block_height // empty')
LAG="?"; num "$H" && num "$RH" && LAG=$((RH - H))
[ -z "$H" ] && ALERTS+="❌ local RPC $LOCAL_RPC not answering\n"
[ "$CU" = true ] && ALERTS+="⚠️ node is catching up\n"
num "$LAG" && [ "$LAG" -gt "$LAG_ALERT" ] && ALERTS+="⚠️ $LAG blocks behind the network\n"
PEERS=$(curl -s -m 5 "$LOCAL_RPC/net_info" | jq -r '.result.n_peers // "?"'); PEERS=${PEERS:-?}

# validator (works with Cosmos SDK 0.47 and 0.50 output)
V=$("$BIN" q staking validator "$VALOPER" --node "$LOCAL_RPC" -o json 2>/dev/null | jq '.validator // .')
STATUS=$(echo "$V" | jq -r '.status // "?"'); JAILED=$(echo "$V" | jq -r '.jailed // false')
TOKENS=$(echo "$V" | jq -r '.tokens // 0'); RATE=$(echo "$V" | jq -r '.commission.commission_rates.rate // 0')
PUB=$("$BIN" comet show-validator --home "$HOME_DIR" 2>/dev/null || "$BIN" tendermint show-validator --home "$HOME_DIR" 2>/dev/null)
MISSED=$("$BIN" q slashing signing-info "$PUB" --node "$LOCAL_RPC" -o json 2>/dev/null | jq -r '(.val_signing_info // .).missed_blocks_counter // "?"')
[ "$JAILED" = true ] && ALERTS+="🚨 VALIDATOR JAILED\n"
[ "$JAILED" != true ] && [ "$STATUS" != BOND_STATUS_BONDED ] && [ "$STATUS" != "?" ] && ALERTS+="⚠️ validator not bonded ($STATUS)\n"
num "$MISSED" && [ "$MISSED" -ge "$MISSED_ALERT" ] && ALERTS+="⚠️ $MISSED missed blocks in the window\n"

BAL="?"
if [ -n "$WALLET" ] && [ -n "$DENOM" ]; then
  B=$("$BIN" q bank balances "$WALLET" --node "$LOCAL_RPC" -o json 2>/dev/null | jq -r --arg d "$DENOM" '.balances[]? | select(.denom==$d) | .amount')
  BAL="$(amt "${B:-0}") $SYMBOL"
fi
DISK=$(df -h "$HOME_DIR" | awk 'NR==2{print $3"/"$2" ("$5")"}')
DPCT=$(df "$HOME_DIR" | awk 'NR==2{gsub("%","",$5); print $5}'); num "$DPCT" && [ "$DPCT" -ge 90 ] && ALERTS+="⚠️ disk ${DPCT}% full\n"

MSG="<b>$NAME validator</b>
Service: $SVC · Synced: $([ "$CU" = false ] && echo yes || echo no) · Peers: $PEERS
Height: ${H:-?} / network ${RH:-?} (behind: $LAG)
Status: ${STATUS#BOND_STATUS_} · Jailed: $JAILED · Missed: $MISSED / $WINDOW
Stake: $(amt "$TOKENS") $SYMBOL · Commission: $(awk -v r="$RATE" 'BEGIN{printf "%.0f%%", r*100}')
Wallet: $BAL · Disk: $DISK"
if [ -n "$ALERTS" ]; then send "🚨 <b>$NAME ALERT</b>
$(printf "$ALERTS")
$MSG"
elif [ "$ALWAYS_REPORT" = 1 ]; then send "✅ $MSG"; fi
