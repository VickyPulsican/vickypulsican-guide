# 6. Monitoring (Telegram bot)

This is the bot Vicky_Pulsican runs on its own Humanode node, made public. Every 2 minutes it checks the node and sends a Telegram alert when something is wrong, then one "recovered" message when it is fine again.

| Check | Alert |
|---|---|
| `humanode-peer` process | ❌ not running |
| Data disk (if `DATA_MOUNT` is set) | ❌ not mounted / not writable |
| RPC `system_health` | ❌ no answer · ⚠️ low peers · ⚠️ syncing |
| Block height | ❌ stuck since the last check |
| `bioauth_status` | ❌ inactive · ⏰ expires within 24 h |

Critical alerts repeat every 10 minutes until fixed. Warnings are sent once.

## Telegram bot

1. Create a bot with [@BotFather](https://t.me/BotFather) and copy the token.
2. Send any message to your bot, then open `https://api.telegram.org/bot<TOKEN>/getUpdates` and copy `chat.id`.

## Install

```bash
apt install -y jq curl
curl -fsSL -o /root/humanode_monitor.sh \
  https://raw.githubusercontent.com/VickyPulsican/vickypulsican-guide/main/guides/mainnet/humanode/validator/scripts/humanode_monitor.sh
chmod +x /root/humanode_monitor.sh
```

Settings go in `/root/humanode_monitor.env` (created in [step 5](05-keep-running.md)). Optional extra lines:

```bash
RPC="http://127.0.0.1:9944"
DATA_DIR="/data/humanode"      # a folder on the data disk, used for the write test
BIOAUTH_WARN_HOURS=24
REPEAT_MIN=10
```

Test it, then add it to cron:

```bash
/root/humanode_monitor.sh
(crontab -l 2>/dev/null; echo "*/2 * * * * /root/humanode_monitor.sh >/dev/null 2>&1") | crontab -
```

To test an alert, stop the node with `/root/humanode_bioauth_mode.sh on`: you get "process NOT running" within 2 minutes. Turn it back on as in step 5.

Script: [scripts/humanode_monitor.sh](scripts/humanode_monitor.sh)

Next: [Maintenance](07-maintenance.md)
