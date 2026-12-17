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

This is the same bot we run on our own node (**NexaRail Validator Stats**), published without our token and addresses. [`scripts/nexarail_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/mainnet/nexarail/validator/scripts/nexarail_monitor.sh) sends a report every 5 minutes: node and validator status, stake, commission, missed blocks, outstanding rewards and commission, wallet balance, chain vs node height, RAM / CPU / disk and uptime.

All settings live in an env file, so the script itself holds no secrets:

```bash
sudo apt install -y jq curl
nano /root/nexarail_monitor.sh                # paste scripts/nexarail_monitor.sh
chmod +x /root/nexarail_monitor.sh

cat > /root/nexarail_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
VALOPER=nxrvaloper1...
WALLET=nxr1...
LOCAL_RPC=http://127.0.0.1:26657
REMOTE_RPC=https://m-nexarail.rpc.utsa.tech
REST_API=https://m-nexarail.api.utsa.tech
SERVICE=nexaraild
HOME_DIR=/root/.nexarail
BIN=/root/go/bin/nexaraild
ENV
chmod 600 /root/nexarail_monitor.env

/root/nexarail_monitor.sh                     # test: a message should arrive
(crontab -l 2>/dev/null; echo '*/5 * * * * /root/nexarail_monitor.sh >> /var/log/nexarail_monitor.log 2>&1') | crontab -
```

Change `LOCAL_RPC`, `BIN` and `HOME_DIR` if your node uses other ports or paths. Bot from [@BotFather](https://t.me/BotFather), chat id from [@userinfobot](https://t.me/userinfobot).
