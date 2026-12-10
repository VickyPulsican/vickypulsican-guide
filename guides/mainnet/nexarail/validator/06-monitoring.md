# 6. Monitoring

## Slashing on NexaRail (live from block 1)

| Event | Rule | Penalty |
|---|---|---|
| Downtime | more than **50% missed** of the last **10,000 blocks** (~7 hours at 5 s) | jail 600 s + **0.01%** slash |
| Double sign | two machines sign with the same key | **5%** slash + permanent tombstone |

Never run the same `priv_validator_key.json` on two servers.

## Quick checks

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'
nexaraild q slashing signing-info $(nexaraild tendermint show-validator) -o json | jq -r '"missed=\(.missed_blocks_counter) jailed_until=\(.jailed_until)"'
curl -s localhost:26657/net_info | jq -r .result.n_peers
```

## Telegram monitor

[`scripts/validator_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/mainnet/nexarail/validator/scripts/validator_monitor.sh) reports sync, peers, bonded / jailed, missed blocks, stake, wallet balance and disk every 5 minutes, and sends an alert when something is wrong. Settings live in a separate env file, so the script itself holds no secrets.

```bash
sudo apt install -y jq curl
nano /root/validator_monitor.sh          # paste scripts/validator_monitor.sh
chmod +x /root/validator_monitor.sh

cat > /root/validator_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
NAME="NexaRail"
BIN=/root/go/bin/nexaraild
HOME_DIR=/root/.nexarail
SERVICE=nexaraild
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=http://5.161.72.48:26657
VALOPER=nxrvaloper1...
WALLET=nxr1...
DENOM=unxrl
SYMBOL=NXRL
WINDOW=10000
MISSED_ALERT=500
ENV
chmod 600 /root/validator_monitor.env

/root/validator_monitor.sh               # test: a message should arrive
(crontab -l 2>/dev/null; echo '*/5 * * * * /root/validator_monitor.sh >> /var/log/validator_monitor.log 2>&1') | crontab -
```

Set `ALWAYS_REPORT=0` in the env file to get messages only when something is wrong. Bot from [@BotFather](https://t.me/BotFather), chat id from [@userinfobot](https://t.me/userinfobot).
