# 6. Monitoring

## Slashing on testnet-2

| Parameter | Value | Meaning |
|---|---|---|
| Signed blocks window | 10,000 blocks | ~15 hours |
| Minimum signed | 5% | sign at least 500 of the last 10,000 |
| Downtime slash | 0.01% | small |
| Downtime jail | **12 hours** | out of the active set for half a day |
| Double sign | 5% slash + tombstone | never run the same key twice |

Live values: `worrelld q slashing params`

## Quick checks

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'
worrelld q slashing signing-info $(worrelld comet show-validator) -o json | jq -r '.val_signing_info // . | "missed=\(.missed_blocks_counter) jailed_until=\(.jailed_until)"'
```

## Telegram monitor

This is the same bot we run on our own node (**Worrell TESTNET-2 Monitor**), published without our token and addresses. [`scripts/worrell_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/testnet/worrell/testnet-2-validator/scripts/worrell_monitor.sh) sends a report every 5 minutes: service status, sync, local vs network height, validator status, missed blocks, stake, voting power, commission, peers, RAM / CPU / disk, uptime and version.

All settings live in an env file, so the script itself holds no secrets:

```bash
sudo apt install -y jq curl
nano /root/worrell_monitor.sh                # paste scripts/worrell_monitor.sh
chmod +x /root/worrell_monitor.sh

cat > /root/worrell_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
VALOPER=worrellvaloper1...
HOME_DIR=/root/.worrell
BIN=/root/go/bin/worrelld
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=https://worrell-testnet2-api.bonynode.online
SERVICE=worrelld
ENV
chmod 600 /root/worrell_monitor.env

/root/worrell_monitor.sh                     # test: a message should arrive
(crontab -l 2>/dev/null; echo '*/5 * * * * /root/worrell_monitor.sh >> /var/log/worrell_monitor.log 2>&1') | crontab -
```

Change `LOCAL_RPC`, `BIN` and `HOME_DIR` if your node uses other ports or paths. Bot from [@BotFather](https://t.me/BotFather), chat id from [@userinfobot](https://t.me/userinfobot).
