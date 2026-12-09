#!/usr/bin/env bash
# =====================================================================
#  GenLayer Clarke validator — Telegram monitor
#  - Runs every 5 min from cron, alerts only when problems start/stop
#  - "--summary" sends a full status report (daily from cron)
#  Config: /root/genlayer_monitor.env (chmod 600), see README / 07-monitoring.md
# =====================================================================
set -u
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$PATH"

ENV_FILE="${ENV_FILE:-/root/genlayer_monitor.env}"
[ -f "$ENV_FILE" ] && . "$ENV_FILE"
: "${TG_TOKEN:?TG_TOKEN missing in $ENV_FILE}"
: "${TG_CHAT:?TG_CHAT missing in $ENV_FILE}"

HOST_LABEL="${HOST_LABEL:-$(hostname)}"
SERVICE="${SERVICE:-genlayer}"
NODE_DIR="${NODE_DIR:-/opt/genlayer/v0.6.1}"
OPS_URL="${OPS_URL:-http://127.0.0.1:9153}"
WEBDRIVER="${WEBDRIVER:-genlayer-node-webdriver}"
NETWORK_FLAG="${NETWORK_FLAG:-testnet-clarke}"
VALIDATOR="${VALIDATOR:-}"                 # validator wallet address (optional, for stake/epoch)
OPERATOR_ACCOUNT="${OPERATOR_ACCOUNT:-}"   # genlayer CLI account name of the operator (optional)
MIN_OPERATOR_GAS="${MIN_OPERATOR_GAS:-2}"  # alert when operator balance (GEN) drops below this
MEM_LIMIT_MB="${MEM_LIMIT_MB:-10240}"
MEM_ALERT_PCT="${MEM_ALERT_PCT:-85}"
LOG_WINDOW="6 min ago"

STATE_DIR=/var/lib/genlayer-monitor
mkdir -p "$STATE_DIR"
LAST_FILE="$STATE_DIR/last_problems"
TMP_HEALTH="$(mktemp)"
trap 'rm -f "$TMP_HEALTH"' EXIT

esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' <<<"$1"; }
short() { local a="$1"; [ ${#a} -gt 12 ] && echo "${a:0:6}…${a: -4}" || echo "$a"; }

send_tg() {
  local text="$1"
  for _ in 1 2; do
    curl -s --max-time 15 -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" \
      --data-urlencode "chat_id=${TG_CHAT}" \
      --data-urlencode "text=${text}" \
      --data-urlencode "parse_mode=HTML" \
      --data-urlencode "disable_web_page_preview=true" | grep -q '"ok":true' && return 0
    sleep 5
  done
  return 1
}

problems=()

# ---------- service ----------
svc="$(systemctl is-active "$SERVICE" 2>/dev/null)"
[ "$svc" = "active" ] || problems+=("Service ${SERVICE}: ${svc}")
since="$(systemctl show "$SERVICE" -p ActiveEnterTimestamp --value 2>/dev/null)"
uptime_txt="n/a"
if [ -n "$since" ] && [ "$svc" = "active" ]; then
  secs=$(( $(date +%s) - $(date -d "$since" +%s 2>/dev/null || date +%s) ))
  uptime_txt="$((secs/86400))d $(((secs%86400)/3600))h $(((secs%3600)/60))m"
fi

# ---------- resources ----------
mem_mb="n/a"
mem_bytes="$(systemctl show "$SERVICE" -p MemoryCurrent --value 2>/dev/null)"
if [[ "$mem_bytes" =~ ^[0-9]+$ ]]; then
  mem_mb=$(( mem_bytes / 1024 / 1024 ))
  [ "$mem_mb" -gt $(( MEM_LIMIT_MB * MEM_ALERT_PCT / 100 )) ] && problems+=("RAM high: ${mem_mb} MB of ${MEM_LIMIT_MB} MB")
fi
cpu="$(ps -C genlayernode,genvm-modules,genvm -o %cpu= 2>/dev/null | awk '{s+=$1} END{printf "%.1f", s}')"
data_size="$(du -sh "$NODE_DIR/data" 2>/dev/null | cut -f1)"
vps_load="$(cut -d' ' -f1-3 /proc/loadavg)"
vps_free="$(free -h | awk '/Mem:/{print $7}')"
disk_pct="$(df -P "$NODE_DIR" 2>/dev/null | awk 'NR==2{print $5}')"
[ -n "$disk_pct" ] && [ "${disk_pct%\%}" -ge 90 ] && problems+=("Disk ${disk_pct} full on node volume")

# ---------- node health ----------
status="unreachable"; version="?"; genvm="?"; moniker="?"; vaddr="?"; net="?"
healthy_n=0; total_n=0; cond_lines=""
if curl -s --max-time 10 "$OPS_URL/health" -o "$TMP_HEALTH" && [ -s "$TMP_HEALTH" ]; then
  parsed="$(python3 - "$TMP_HEALTH" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    print("K status parse_error"); sys.exit()
for k in ("status", "node_version", "genvm_version", "validator_moniker", "validator_address", "network"):
    print("K", k, d.get(k, "?"))
c = d.get("conditions", {})
ok = sum(1 for v in c.values() if v.get("state") == "healthy")
known = sum(1 for v in c.values() if v.get("state") != "unknown")
print("N", ok, known)
for k, v in sorted(c.items()):
    st = v.get("state", "?")
    if st not in ("healthy", "unknown"):
        print("C", k, st, v.get("reason", ""))
PY
)"
  get() { awk -v k="$1" '$1=="K" && $2==k {print $3}' <<<"$parsed"; }
  status="$(get status)"; version="$(get node_version)"; genvm="$(get genvm_version)"
  moniker="$(get validator_moniker)"; vaddr="$(get validator_address)"; net="$(get network)"
  read -r _ healthy_n total_n < <(grep '^N' <<<"$parsed")
  while read -r _ k st reason; do
    [ -n "$k" ] || continue
    problems+=("${k}: ${st}${reason:+ (${reason})}")
    cond_lines+="  ⚠️ ${k}: ${st}"$'\n'
  done < <(grep '^C' <<<"$parsed")
else
  problems+=("Health endpoint unreachable (${OPS_URL}/health)")
fi
[ -z "$VALIDATOR" ] && [ "$vaddr" != "?" ] && VALIDATOR="$vaddr"

# ---------- webdriver ----------
wd="$(docker inspect -f '{{.State.Status}}/{{if .State.Health}}{{.State.Health.Status}}{{else}}nohealth{{end}}' "$WEBDRIVER" 2>/dev/null || echo missing)"
[[ "$wd" == running/healthy || "$wd" == running/nohealth ]] || problems+=("WebDriver: ${wd}")

# ---------- logs: sync + key/limit errors ----------
logs="$(journalctl -u "$SERVICE" --since "$LOG_WINDOW" --no-pager -o cat 2>/dev/null)"
synced="$(grep -oP 'syncedUpTo=\K[0-9]+' <<<"$logs" | tail -1)"
behind="$(grep -oP 'blocksBehind=\K[0-9]+' <<<"$logs" | tail -1)"
[ -n "$behind" ] && [ "$behind" -gt 50 ] && problems+=("Sync lagging: ${behind} blocks behind")
key_re='429|rate.?limit|quota|exceeded|402|insufficient|billing|credit|401|unauthori[sz]ed|forbidden|invalid.?api.?key'
llm_err=""
for prov in pearl google; do
  n="$(grep -iE "$key_re" <<<"$logs" | grep -ic "$prov")"
  [ "${n:-0}" -gt 0 ] && problems+=("LLM ${prov}: ${n} limit/key errors (6 min)")
  llm_err+="${prov} ${n:-0} · "
done
n_rpc="$(grep -iE "$key_re" <<<"$logs" | grep -iE 'rpc|websocket|wss|conduit|rollup' | grep -viE 'pearl|google' | wc -l)"
[ "${n_rpc:-0}" -gt 0 ] && problems+=("Chain RPC: ${n_rpc} limit/key errors (6 min)")
n_timeout="$(grep -iE 'vote.?timeout|voted timeout|llm_request_failed' <<<"$logs" | wc -l)"

# ---------- operator gas + stake (CLI, optional) ----------
op_bal="n/a"; self_stake="n/a"; epoch="n/a"
if command -v genlayer >/dev/null 2>&1; then
  if [ -n "$OPERATOR_ACCOUNT" ]; then
    op_bal="$(timeout 30 genlayer account show --account "$OPERATOR_ACCOUNT" --network "$NETWORK_FLAG" 2>/dev/null | grep -oP "balance: '\K[0-9.]+" | head -1)"
    if [ -n "$op_bal" ]; then
      awk -v b="$op_bal" -v m="$MIN_OPERATOR_GAS" 'BEGIN{exit !(b<m)}' && problems+=("Operator gas low: ${op_bal} GEN (< ${MIN_OPERATOR_GAS})")
      op_bal="$(printf '%.2f' "$op_bal")"
    else op_bal="n/a"; fi
  fi
  if [ "${1:-}" = "--summary" ] && [ -n "$VALIDATOR" ] && [ "$VALIDATOR" != "?" ]; then
    vi="$(timeout 40 genlayer staking validator-info "$VALIDATOR" --network "$NETWORK_FLAG" 2>/dev/null)"
    self_stake="$(grep -oP 'Self \(vStake\):\s*\K[0-9.]+' <<<"$vi" | head -1)"; self_stake="${self_stake:-n/a}"
    epoch="$(grep -oP 'Current epoch:\s*\K[0-9]+' <<<"$vi" | head -1)"; epoch="${epoch:-n/a}"
  fi
fi

# ---------- message ----------
now="$(date -u '+%Y-%m-%d %H:%M UTC')"
case "$status" in healthy) s_icon="🟢";; warning|degraded) s_icon="🟡";; *) s_icon="🔴";; esac

report="<b>🛡 GenLayer Clarke · $(esc "$HOST_LABEL")</b>
━━━━━━━━━━━━━━━━━━
${s_icon} <b>Status:</b> $(esc "$status")   (${healthy_n}/${total_n} checks healthy)
🏷 <b>Validator:</b> $(esc "$moniker") <code>$(short "$vaddr")</code>
⚙️ <b>Node:</b> $(esc "$version") · GenVM $(esc "$genvm") · $(esc "$net")
⏱ <b>Uptime:</b> ${uptime_txt}
📦 <b>Synced block:</b> ${synced:-n/a}${behind:+ (behind ${behind})}

💰 <b>Stake & gas</b>
  Self-stake: ${self_stake} GEN · Epoch: ${epoch}
  Operator gas: ${op_bal} GEN

🧠 <b>LLM</b>
  Errors (6m): ${llm_err% · }
  Timeout/fail lines (6m): ${n_timeout}

🖥 <b>Resources</b>
  RAM: ${mem_mb} MB / ${MEM_LIMIT_MB} MB · CPU: ${cpu}%
  Data: ${data_size:-n/a} · Disk: ${disk_pct:-n/a}
  VPS load: ${vps_load} · Free RAM: ${vps_free}
  WebDriver: ${wd}"
[ -n "$cond_lines" ] && report+="

🩺 <b>Health issues</b>
$(esc "$cond_lines")"

if [ "${1:-}" = "--summary" ]; then
  send_tg "📊 <b>Daily report</b>
${report}
━━━━━━━━━━━━━━━━━━
🕒 ${now}"
  exit 0
fi

current="$(printf '%s\n' "${problems[@]}" | sed '/^$/d' | sort)"
last="$(cat "$LAST_FILE" 2>/dev/null)"
if [ "$current" != "$last" ]; then
  if [ -n "$current" ]; then
    plist="$(printf -- '• %s\n' "${problems[@]}")"
    send_tg "🚨 <b>ALERT</b>
$(esc "$plist")

${report}
━━━━━━━━━━━━━━━━━━
🕒 ${now}" && printf '%s' "$current" > "$LAST_FILE"
  else
    send_tg "✅ <b>RECOVERED</b>

${report}
━━━━━━━━━━━━━━━━━━
🕒 ${now}" && printf '%s' "$current" > "$LAST_FILE"
  fi
fi
