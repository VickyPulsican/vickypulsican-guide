# 6. Monitoring

## Slashing (genesis parameters)

| Parameter | Value | Meaning |
|---|---|---|
| `signed_blocks_window` | 100 blocks | ~17 minutes at 10 s |
| `min_signed_per_window` | 50% | miss more than 50 → jailed |
| `downtime_jail_duration` | 600 s | minimum time in jail |
| `slash_fraction_downtime` | 1% | stake lost for downtime |
| `slash_fraction_double_sign` | 5% | plus a permanent tombstone |

About **8 minutes offline is enough to be jailed**. Check the live values any time: `mucoind q slashing params`

## Quick checks

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'
mucoind q slashing signing-info $(mucoind comet show-validator) -o json | jq -r '.val_signing_info // . | "missed=\(.missed_blocks_counter) jailed_until=\(.jailed_until)"'
curl -s localhost:26657/net_info | jq -r .result.n_peers
```

## Telegram monitor

[`scripts/validator_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/mainnet/mucoin/validator/scripts/validator_monitor.sh) reports sync, peers, bonded / jailed, missed blocks, stake, balance and disk. With a 100-block window, run it **every minute**.

```bash
nano /root/validator_monitor.sh          # paste scripts/validator_monitor.sh
chmod +x /root/validator_monitor.sh

cat > /root/validator_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
NAME="MuCoin"
BIN=/root/go/bin/mucoind
HOME_DIR=/root/.mucoin
SERVICE=mucoind
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=https://rpc.mucoin.org
VALOPER=mucvaloper1...
WALLET=muc1...
DENOM=umuc
SYMBOL=MUC
WINDOW=100
MISSED_ALERT=10
LAG_ALERT=5
ALWAYS_REPORT=0
ENV
chmod 600 /root/validator_monitor.env

ALWAYS_REPORT=1 /root/validator_monitor.sh      # test: a message should arrive
(crontab -l 2>/dev/null; echo '* * * * * /root/validator_monitor.sh >> /var/log/validator_monitor.log 2>&1') | crontab -
```

`ALWAYS_REPORT=0` sends a message only when something is wrong (good for a 1-minute check).
