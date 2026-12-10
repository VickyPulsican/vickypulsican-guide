# 6. Monitoring

## Slashing (genesis parameters)

| Parameter | Value | Meaning |
|---|---|---|
| `signed_blocks_window` | 100 blocks | ~8 minutes at 5 s |
| `min_signed_per_window` | 50% | miss more than 50 → jailed |
| `downtime_jail_duration` | 600 s | minimum time in jail |
| `slash_fraction_downtime` | 1% | stake lost for downtime |
| `slash_fraction_double_sign` | 5% | plus a permanent tombstone |

About **4 minutes offline is enough to be jailed**: restarts for upgrades must be quick. Live values: `atlasd q slashing params`

## Quick checks

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'
atlasd q slashing signing-info $(atlasd comet show-validator) -o json | jq -r '.val_signing_info // . | "missed=\(.missed_blocks_counter) jailed_until=\(.jailed_until)"'
```

## Telegram monitor

This is the same bot we run on our own node (**Atlas DePIN Monitor**), published without our token and addresses. [`scripts/atlas_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/testnet/atlas-depin/validator/scripts/atlas_monitor.sh) sends a report every 5 minutes: service status, sync, local vs network height, peers, bonded / jailed, voting power, missed blocks, RAM / CPU / disk, node storage and version.

All settings live in an env file, so the script itself holds no secrets:

```bash
sudo apt install -y jq curl
nano /root/atlas_monitor.sh                # paste scripts/atlas_monitor.sh
chmod +x /root/atlas_monitor.sh

cat > /root/atlas_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
VALOPER=atlvaloper1...
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=
SERVICE=atlasd
BIN=/root/go/bin/atlasd
HOME_DIR=/root/.atlas
ENV
chmod 600 /root/atlas_monitor.env

/root/atlas_monitor.sh                     # test: a message should arrive
(crontab -l 2>/dev/null; echo '*/5 * * * * /root/atlas_monitor.sh >> /var/log/atlas_monitor.log 2>&1') | crontab -
```

Change `LOCAL_RPC`, `BIN` and `HOME_DIR` if your node uses other ports or paths. Bot from [@BotFather](https://t.me/BotFather), chat id from [@userinfobot](https://t.me/userinfobot).

With a 100-block slashing window, also watch the missed-blocks line closely, or run the bot every minute (`* * * * *`).
