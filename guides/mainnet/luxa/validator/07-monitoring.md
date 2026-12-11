# 7. Monitoring

## Why it matters on LUXA

| Slashing parameter | Value | Meaning |
|---|---|---|
| `signed_blocks_window` | 5000 blocks | Downtime is measured over the last 5000 blocks |
| `min_signed_per_window` | 5% | Sign at least 250 of them. Miss **more than 4750** and you are jailed |
| `downtime_jail_duration` | 10 minutes | Minimum time in jail |
| `slash_fraction_downtime` | 0.01% | Stake lost for downtime |
| `slash_fraction_double_sign` | 5% | Stake lost for double signing, plus a permanent ban |

These values come from governance [proposal #1](https://luxa-api.vickypulsican.com/cosmos/gov/v1/proposals/1), passed on 11 Dec 2026. Before it the window was only 100 blocks (jail after ~5 minutes down, 1% slash).

With blocks every ~6–7 seconds, a validator can now be down **about 8 to 9 hours** before it is jailed. That is room for a restart or an upgrade, not a reason to watch less: a node that stops signing should still be noticed within minutes.

Check the live values any time: `luxad q slashing params`

## Quick checks

```bash
# synced?
luxad status 2>&1 | jq -r '.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'

# missed blocks in the current window
luxad q slashing signing-info $(luxad comet show-validator) -o json | jq -r '.val_signing_info // . | "missed=\(.missed_blocks_counter) jailed_until=\(.jailed_until)"'

# jailed / bonded?
luxad q staking validator <luxavaloper...> -o json | jq -r '.validator // . | "jailed=\(.jailed) status=\(.status)"'

# peers
curl -s localhost:26657/net_info | jq -r .result.n_peers
```

## Telegram alerts

This is the same bot we run for our LUXA validator, published without our token and addresses. [`scripts/luxa_monitor.sh`](https://github.com/VickyPulsican/vickypulsican-guide/blob/main/guides/mainnet/luxa/validator/scripts/luxa_monitor.sh) runs every minute and messages you when:

- the validator's P2P port stops answering (server or `luxad` down),
- missed blocks go up (warning at 10, critical at 1000; jail is at 4750),
- the validator is jailed or not bonded,
- the public RPC / API all fail,

and repeats an open alert every 30 minutes, plus one short daily report.

```bash
sudo apt install -y jq curl
nano /root/luxa_monitor.sh               # paste scripts/luxa_monitor.sh
chmod +x /root/luxa_monitor.sh

cat > /root/luxa_monitor.env << 'ENV'
BOT_TOKEN=123456:your-telegram-bot-token
CHAT_ID=your-chat-id
LABEL=YourMoniker
VALOPER=luxavaloper1...
VALCONS=luxavalcons1...          # luxad comet show-address
NODE_HOST=203.0.113.10           # public IP of the validator server
NODE_P2P=26656
ENV
chmod 600 /root/luxa_monitor.env

/root/luxa_monitor.sh                    # test run
(crontab -l 2>/dev/null; echo '* * * * * /root/luxa_monitor.sh >/dev/null 2>&1') | crontab -
```

> **Watch from a different server.** A monitor on the validator's own server goes silent exactly when that server dies. Run it on another machine, and point it at your node's RPC with a public RPC as fallback.

## Before any maintenance

- Plan restarts and upgrades to finish in **under 3 minutes**.
- Never reboot the validator server without watching the logs.
- Keep at least a few healthy peers: `n_peers` above 3.

Next: [8. Updates](08-updates.md)
