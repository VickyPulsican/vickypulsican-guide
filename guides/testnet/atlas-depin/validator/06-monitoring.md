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

[`scripts/validator_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/testnet/atlas-depin/validator/scripts/validator_monitor.sh) reports sync, peers, bonded / jailed, missed blocks, stake, balance and disk. With a 100-block window, run it **every minute** and only report problems:

```bash
nano /root/validator_monitor.sh          # paste scripts/validator_monitor.sh
chmod +x /root/validator_monitor.sh

cat > /root/validator_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
NAME="Atlas DePIN"
BIN=/root/go/bin/atlasd
HOME_DIR=/root/.atlas
SERVICE=atlasd
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=
VALOPER=atlvaloper1...
WALLET=atl1...
DENOM=uatl
SYMBOL=ATL
WINDOW=100
MISSED_ALERT=10
LAG_ALERT=10
ALWAYS_REPORT=0
ENV
chmod 600 /root/validator_monitor.env

ALWAYS_REPORT=1 /root/validator_monitor.sh      # test: a message should arrive
(crontab -l 2>/dev/null; echo '* * * * * /root/validator_monitor.sh >> /var/log/validator_monitor.log 2>&1') | crontab -
```

Set `REMOTE_RPC` to any public Atlas RPC you trust to also get "blocks behind" alerts.
