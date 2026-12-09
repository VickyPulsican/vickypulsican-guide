# 7. Monitoring (Telegram)

[`scripts/genlayer_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/testnet/genlayer/clarke-validator/scripts/genlayer_monitor.sh) checks the node every 5 minutes and sends:

- 🚨 **ALERT** — when a problem starts or changes
- ✅ **RECOVERED** — when everything is healthy again
- 📊 **Daily report** — full status once a day

No spam: if nothing changes, nothing is sent.

## What it checks

| Area | Checks | Alerts when |
|---|---|---|
| Service | systemd state, uptime | not `active` |
| Health | every condition on `:9153/health` | any condition not healthy |
| Sync | latest synced block, blocks behind | > 50 blocks behind |
| WebDriver | container state + healthcheck | not running/healthy |
| LLM | Pearl / Google errors in logs (429, quota, billing, 401…) | any limit/key error |
| Chain RPC | Conduit limit/key errors in logs | any |
| Operator gas | operator balance via CLI | below `MIN_OPERATOR_GAS` |
| Resources | node RAM/CPU, data size, disk %, VPS load, free RAM | RAM > 85% of limit, disk ≥ 90% |
| Stake & epoch | self-stake, current epoch (daily report) | — |

## Setup

### 1. Create a bot

Telegram → **@BotFather** → `/newbot` → copy the token. Add the bot to your alerts chat/group.

### 2. Install the script

```bash
nano /root/genlayer_monitor.sh        # paste scripts/genlayer_monitor.sh
chmod 700 /root/genlayer_monitor.sh
```

### 3. Config

```bash
install -m 600 /dev/null /root/genlayer_monitor.env
nano /root/genlayer_monitor.env
```

```ini
TG_TOKEN=<bot token>
TG_CHAT=<chat id>
HOST_LABEL="My Server"
NODE_DIR=/opt/genlayer/v0.6.1
OPERATOR_ACCOUNT=<operator CLI account name>
MIN_OPERATOR_GAS=2
MEM_LIMIT_MB=10240
```

Values with spaces need quotes (`HOST_LABEL="My Server"`).
`OPERATOR_ACCOUNT` is optional — it enables the operator gas check (needs the `genlayer` CLI on the server).

### 4. Test

```bash
/root/genlayer_monitor.sh --summary
```

You should receive a 📊 Daily report in Telegram.

### 5. Cron

```bash
cat > /etc/cron.d/genlayer-monitor <<'EOF'
*/5 * * * * root /root/genlayer_monitor.sh >/dev/null 2>&1
0 4 * * *   root /root/genlayer_monitor.sh --summary >/dev/null 2>&1
EOF
```

`0 4 * * *` = 04:00 UTC. Adjust to your timezone.

### 6. Test an alert (optional)

```bash
docker stop genlayer-node-webdriver    # 🚨 within 5 min
docker start genlayer-node-webdriver   # ✅ after the node re-checks WebDriver
```

> `docker update` resource limits survive restarts but not `--force-recreate` — reapply them after recreating.

Next: [Troubleshooting →](08-troubleshooting.md)
