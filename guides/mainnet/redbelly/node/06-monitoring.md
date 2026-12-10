# 6. Monitoring

## Why it matters

| State | Trigger | Result |
|---|---|---|
| Chilling | fewer than 50 missed rounds in a 100-round window | warning level |
| **Jailed** | more than 25 missed rounds in a 50-round window, **or inactive for more than 5 minutes** | removed from the governor set, **20% of stake slashed** |
| Tombstoned | jailed 4 times without proving the downtime was unintentional | cannot rejoin, **entire stake slashed** |

A jailed operator can prove the inactivity was unintentional within 21 days, or wait 4 weeks and top up the slashed coins. Source: [Redbelly governance](https://vine.redbelly.network/nodes/governance/).

Planned downtime (server move, reboot): **tell Redbelly at least 3 days before**.

## Telegram monitor

[`scripts/redbelly_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/mainnet/redbelly/node/scripts/redbelly_monitor.sh) runs every 5 minutes and sends: network vs node block, blocks behind, sync status, candidate / governor, vote and signing address balances, RBNT price, SSL days left, CPU / RAM / disk. It alerts when the node falls behind, stops, or the vote balance gets low.

```bash
sudo apt install -y jq bc curl
nano /root/redbelly_monitor.sh          # paste scripts/redbelly_monitor.sh
chmod +x /root/redbelly_monitor.sh

cat > /root/redbelly_monitor.env <<'E'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
DOMAIN=rbn.example.com
VOTING_ADDRESS=0xYourVoteAddress
SIGNING_ADDRESS=0xYourSigningAddress
E
chmod 600 /root/redbelly_monitor.env

/root/redbelly_monitor.sh               # test: a message should arrive
(crontab -l 2>/dev/null; echo '*/5 * * * * /root/redbelly_monitor.sh >> /var/log/redbelly_monitor.log 2>&1') | crontab -
```

Create the bot with [@BotFather](https://t.me/BotFather); get your chat id from [@userinfobot](https://t.me/userinfobot).
