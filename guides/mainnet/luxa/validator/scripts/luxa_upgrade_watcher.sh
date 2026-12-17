#!/bin/bash
# LUXA upgrade watcher: waits for the upgrade halt, then swaps luxad + libwasmvm and restarts.
# Guide: https://github.com/VickyPulsican/vickypulsican-guide/tree/main/guides/mainnet/luxa/validator (step 8)
# Run in tmux:
#   tmux new -d -s luxa-up "NAME=v2.0.0 HEIGHT=720000 NEW=$HOME/luxa-v2.0.0 ENV_FILE=/root/luxa_monitor.env $HOME/luxa_upgrade_watcher.sh"
# NEW must hold luxad, libwasmvm.x86_64.so and SHA256SUMS.txt from the official release.
# Telegram (optional): BOT_TOKEN and CHAT_ID in ENV_FILE. No secrets in this script.

ENV_FILE="${ENV_FILE:-/root/luxa_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
NAME="${NAME:?set NAME (upgrade name, e.g. v2.0.0)}"
HEIGHT="${HEIGHT:?set HEIGHT (upgrade height)}"
NEW="${NEW:?set NEW (folder with the new release files)}"
SVC="${SVC:-luxad}"                              # systemd service name
BIN="${BIN:-$(command -v luxad)}"                # path of the running binary
LIB="${LIB:-/lib/libwasmvm.x86_64.so}"
HOME_DIR="${HOME_DIR:-$HOME/.luxa}"
RPC="${RPC:-http://localhost:26657}"             # your node's local RPC
BAK="${BAK:-$HOME/luxa-backup-before-$NAME}"
LOG="${LOG:-/root/luxa_upgrade.log}"

log(){ echo "$(date -u '+%F %T UTC') $*" | tee -a "$LOG"; }
tg(){ [ -n "$BOT_TOKEN" ] && curl -s -m 15 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" -d chat_id="$CHAT_ID" --data-urlencode text="🪐 LUXA upgrade $NAME ($SVC): $1" >/dev/null; log "$1"; }
height(){ local h; h=$(curl -s -m 5 "$RPC/status" 2>/dev/null | jq -r '.result.sync_info.latest_block_height // empty' 2>/dev/null); echo "${h:-0}"; }

# --- checks before waiting ---
[ -x "$BIN" ] || { log "❌ binary not found ($BIN)"; exit 1; }
cd "$NEW" || { log "❌ $NEW missing"; exit 1; }
sha256sum -c SHA256SUMS.txt --ignore-missing >/dev/null || { tg "❌ checksum FAILED in $NEW, watcher stopped"; exit 1; }
CUR=$("$BIN" version 2>&1)
[ "$CUR" = "$NAME" ] && { log "Already on $NAME, nothing to do"; exit 0; }
tg "watcher started (current $CUR), waiting for height $HEIGHT (now $(height))"

# --- wait for the halt (never swap early) ---
SINCE=$(date '+%F %T')
until journalctl -u "$SVC" --since "$SINCE" --no-pager 2>/dev/null | grep -q "UPGRADE \"$NAME\" NEEDED"; do
  sleep 5
done
log "halt seen at height $(height)"

# --- swap ---
systemctl stop "$SVC"; sleep 3
mkdir -p "$BAK"
cp -a "$BIN" "$BAK/luxad.$CUR"
[ -f "$LIB" ] && cp -a "$LIB" "$BAK/"
[ -f "$HOME_DIR/data/priv_validator_state.json" ] && cp -a "$HOME_DIR/data/priv_validator_state.json" "$BAK/priv_validator_state.json.at-halt"
install -m 755 "$NEW/luxad" "$BIN"
[ -f "$NEW/libwasmvm.x86_64.so" ] && install -m 755 "$NEW/libwasmvm.x86_64.so" "$LIB"
ldconfig

V=$("$BIN" version 2>&1)
L=$(ldd "$BIN" | grep -o "libwasmvm.x86_64.so => [^ ]*")
if [ "$V" != "$NAME" ] || ! echo "$L" | grep -q "$LIB"; then
  tg "❌ new binary check FAILED (version=$V, lib=$L). Node is STOPPED, check by hand. Backups in $BAK"
  exit 1
fi
log "binary $V, $L"

systemctl start "$SVC"
tg "binary swapped to $NAME, node started. Waiting for new blocks..."

# --- confirm new blocks ---
for i in $(seq 1 60); do
  sleep 20
  H=$(height)
  if [ "$H" -gt "$HEIGHT" ]; then
    sleep 60; H2=$(height)
    if [ "$H2" -gt "$H" ]; then tg "✅ DONE: $NAME running, height $H2 and moving"; exit 0; fi
  fi
  if ! systemctl is-active -q "$SVC"; then
    tg "❌ $SVC not running after upgrade. Last log: $(journalctl -u "$SVC" -n 3 --no-pager | tail -c 600)"; exit 1
  fi
done
tg "⚠️ $NAME running but no new block after 20 min (height $(height)). Maybe waiting for 2/3 of validators"
