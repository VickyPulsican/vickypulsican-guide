#!/usr/bin/env bash
# LUXA (luxa-1) validator monitor -> Telegram. The bot Vicky_Pulsican uses, made public.
# Run it on a DIFFERENT server than the validator, so it still alerts if the validator server dies.
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/mainnet/luxa/validator
# Settings: /root/luxa_monitor.env (BOT_TOKEN, CHAT_ID, VALOPER, VALCONS, NODE_HOST, LABEL ...)
# Cron: every minute (slashing budget is only a few minutes)

set -u
ENV_FILE="${ENV_FILE:-/root/luxa_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"

: "${BOT_TOKEN:?set BOT_TOKEN in $ENV_FILE}"
: "${CHAT_ID:?set CHAT_ID in $ENV_FILE}"
VALOPER="${VALOPER:?set VALOPER (luxavaloper1...) in $ENV_FILE}"
LABEL="${LABEL:-my validator}"           # name shown in the messages
VALCONS="${VALCONS:-}"                       # luxavalcons1... (luxad comet show-address)
# Own endpoints first, official as fallback (alert only if ALL fail)
API_LIST="${API_LIST:-https://luxa-api.vickypulsican.com https://api.luxaecosystem.xyz}"
RPC_LIST="${RPC_LIST:-https://luxa-rpc.vickypulsican.com https://rpc.luxaecosystem.xyz}"
NODE_HOST="${NODE_HOST:?set NODE_HOST (public IP of the validator) in $ENV_FILE}"
NODE_P2P="${NODE_P2P:-29656}"
MISS_WARN="${MISS_WARN:-10}"                 # missed blocks in window -> warning
MISS_CRIT="${MISS_CRIT:-1000}"               # -> critical (jail at 4750 of 5000)
REMIND_MIN="${REMIND_MIN:-30}"               # repeat an open alert every N minutes
HB_TIME="${HB_TIME:-0400}"                   # daily heartbeat, UTC HHMM (0400 = 9 AM PKT)
STATE_DIR=/root/.luxa_monitor
mkdir -p "$STATE_DIR"
now=$(date +%s)

send() {
  curl -s -m 10 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
    -d chat_id="$CHAT_ID" -d parse_mode=HTML --data-urlencode text="$1" >/dev/null
}

# alert <key> <msg>: send once, then remind every REMIND_MIN minutes
alert() {
  local f="$STATE_DIR/$1"
  if [ -f "$f" ] && [ $(( now - $(stat -c %Y "$f") )) -lt $(( REMIND_MIN * 60 )) ]; then return; fi
  send "🔴 <b>LUXA $LABEL</b>
$2"
  touch "$f"
}

# resolve <key> <msg>: send recovery only if the alert was open
resolve() {
  local f="$STATE_DIR/$1"
  if [ -f "$f" ]; then
    send "🟢 <b>LUXA $LABEL</b>
$2"
    rm -f "$f"
  fi
}

if [ "${1:-}" = "--test" ]; then
  send "✅ <b>LUXA monitor</b> test message from $(hostname)"
  echo "test sent"; exit 0
fi

# ---------- 1. validator node reachable (P2P port) ----------
p2p_ok=0
for i in 1 2; do
  if timeout 5 bash -c "</dev/tcp/$NODE_HOST/$NODE_P2P" 2>/dev/null; then p2p_ok=1; break; fi
  sleep 10
done
if [ "$p2p_ok" = 1 ]; then
  resolve p2p "Node P2P $NODE_HOST:$NODE_P2P reachable again"
else
  alert p2p "Node P2P $NODE_HOST:$NODE_P2P NOT reachable (server or luxad down?)"
fi

# api_get <path>: first API in API_LIST that returns valid JSON
api_get() {
  local a out
  for a in $API_LIST; do
    out=$(curl -s -m 10 "$a$1")
    if echo "$out" | jq -e . >/dev/null 2>&1; then echo "$out"; return 0; fi
  done
  return 1
}

# ---------- 2. Chain progressing (own RPC, fallback official) ----------
height=""; used_rpc=""
for r in $RPC_LIST; do
  height=$(curl -s -m 10 "$r/status" | jq -r '.result.sync_info.latest_block_height // empty' 2>/dev/null)
  [ -n "$height" ] && { used_rpc="$r"; break; }
done
if [ -z "$height" ]; then
  alert rpc "All RPCs down ($RPC_LIST), cannot verify chain"
else
  resolve rpc "RPC responding again via $used_rpc"
  last_h=$(cat "$STATE_DIR/last_height" 2>/dev/null || echo 0)
  stall=$(cat "$STATE_DIR/stall_count" 2>/dev/null || echo 0)
  if [ "$height" = "$last_h" ]; then stall=$((stall + 1)); else stall=0; fi
  echo "$height" > "$STATE_DIR/last_height"
  echo "$stall" > "$STATE_DIR/stall_count"
  if [ "$stall" -ge 3 ]; then
    alert stall "Chain height stuck at $height for ${stall}+ min (network halt?)"
  else
    resolve stall "Chain moving again (height $height)"
  fi
fi

# ---------- 3. Validator status ----------
val_json=$(api_get "/cosmos/staking/v1beta1/validators/$VALOPER")
status=$(echo "$val_json" | jq -r '.validator.status // empty' 2>/dev/null)
if [ -z "$status" ]; then
  # validator not created yet (or API down) -> nothing more to check
  exit 0
fi
jailed=$(echo "$val_json" | jq -r '.validator.jailed')
tokens=$(echo "$val_json" | jq -r '.validator.tokens')

if [ "$jailed" = "true" ]; then
  alert jailed "⛓ Validator is JAILED. Unjail: luxad tx slashing unjail --from validator"
else
  resolve jailed "Validator no longer jailed"
fi
if [ "$status" != "BOND_STATUS_BONDED" ] && [ "$jailed" != "true" ]; then
  alert bonded "Validator not in active set: $status"
else
  resolve bonded "Validator back in active set (BONDED)"
fi

# ---------- 4. Missed blocks ----------
missed="n/a"
if [ -n "$VALCONS" ]; then
  si=$(api_get "/cosmos/slashing/v1beta1/signing_infos/$VALCONS")
  missed=$(echo "$si" | jq -r '.val_signing_info.missed_blocks_counter // empty' 2>/dev/null)
  tomb=$(echo "$si" | jq -r '.val_signing_info.tombstoned // empty' 2>/dev/null)
  if [ -n "$missed" ]; then
    if [ "$missed" -ge "$MISS_CRIT" ]; then
      rm -f "$STATE_DIR/miss_warn"
      alert miss_crit "🚨 Missed $missed/5000 blocks (jail at 4750). Check luxad NOW"
    elif [ "$missed" -ge "$MISS_WARN" ]; then
      resolve miss_crit "Missed blocks dropped to $missed/5000"
      alert miss_warn "⚠️ Missed $missed/5000 blocks in the signing window"
    else
      resolve miss_crit "Signing normal again (missed $missed/5000)"
      resolve miss_warn "Signing normal again (missed $missed/5000)"
    fi
  fi
  [ "$tomb" = "true" ] && alert tomb "💀 Validator TOMBSTONED (double sign)"
fi

# ---------- 5. Daily heartbeat ----------
if [ "$(date -u +%H%M)" = "$HB_TIME" ]; then
  send "📊 <b>LUXA $LABEL</b> · daily
Status: $status | Jailed: $jailed
Missed: $missed/5000 | Stake: $(( ${tokens:-0} / 1000000 )) LUXA
Chain height: ${height:-?}"
fi
