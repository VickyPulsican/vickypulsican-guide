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

[`scripts/validator_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/testnet/worrell/testnet-2-validator/scripts/validator_monitor.sh) reports sync, peers, bonded / jailed, missed blocks, stake, balance and disk every 5 minutes, and alerts on problems.

```bash
nano /root/validator_monitor.sh          # paste scripts/validator_monitor.sh
chmod +x /root/validator_monitor.sh

cat > /root/validator_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
NAME="Worrell T2"
BIN=/root/go/bin/worrelld
HOME_DIR=/root/.worrell
SERVICE=worrelld
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=https://worrell-rpc-t2.crptcpchk.com
VALOPER=worrellvaloper1...
WALLET=worrell1...
DENOM=uworrell
SYMBOL=WORRELL
WINDOW=10000
MISSED_ALERT=500
ENV
chmod 600 /root/validator_monitor.env

/root/validator_monitor.sh               # test: a message should arrive
(crontab -l 2>/dev/null; echo '*/5 * * * * /root/validator_monitor.sh >> /var/log/validator_monitor.log 2>&1') | crontab -
```
