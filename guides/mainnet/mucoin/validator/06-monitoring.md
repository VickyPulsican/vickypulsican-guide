# 6. Monitoring

## Slashing (live parameters, checked 2026-12-11)

| Parameter | Value | Meaning |
|---|---|---|
| `signed_blocks_window` | 2,000 blocks | ~5.5 hours at 10 s |
| `min_signed_per_window` | **95%** | miss more than **100** of the 2,000 → jailed |
| `downtime_jail_duration` | 10 minutes | minimum time in jail |
| `slash_fraction_downtime` | 1% | stake lost for downtime |
| `slash_fraction_double_sign` | 5% | plus a permanent tombstone |

About **17 minutes offline is enough to be jailed**, and the 100-block budget is shared across the whole 5.5-hour window: many short outages add up. Governance can change these; check the live values any time: `mucoind q slashing params`

## Quick checks

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'
mucoind q slashing signing-info $(mucoind comet show-validator) -o json | jq -r '.val_signing_info // . | "missed=\(.missed_blocks_counter) jailed_until=\(.jailed_until)"'
curl -s localhost:26657/net_info | jq -r .result.n_peers
```

## Telegram monitor

This is the same bot we run on our own node (**MuCoin Node Monitor**), published without our token and addresses. [`scripts/mucoin_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/mainnet/mucoin/validator/scripts/mucoin_monitor.sh) sends a report every 5 minutes: service status, sync, local vs network height, peers, RAM / CPU / disk, uptime, moniker and version.

All settings live in an env file, so the script itself holds no secrets:

```bash
sudo apt install -y jq curl
nano /root/mucoin_monitor.sh                # paste scripts/mucoin_monitor.sh
chmod +x /root/mucoin_monitor.sh

cat > /root/mucoin_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=https://rpc.mucoin.org
SERVICE=mucoind
BIN=/root/go/bin/mucoind
HOME_DIR=/root/.mucoin
ENV
chmod 600 /root/mucoin_monitor.env

/root/mucoin_monitor.sh                     # test: a message should arrive
(crontab -l 2>/dev/null; echo '*/5 * * * * /root/mucoin_monitor.sh >> /var/log/mucoin_monitor.log 2>&1') | crontab -
```

Change `LOCAL_RPC`, `BIN` and `HOME_DIR` if your node uses other ports or paths. Bot from [@BotFather](https://t.me/BotFather), chat id from [@userinfobot](https://t.me/userinfobot).

The MuCoin bot reports node health. For validator status use the quick checks above; you may miss only 100 blocks per 2,000, so check missed blocks often.
