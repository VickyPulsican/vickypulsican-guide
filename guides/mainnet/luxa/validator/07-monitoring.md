# 7. Monitoring

## Why it matters on LUXA

| Slashing parameter | Value | Meaning |
|---|---|---|
| `signed_blocks_window` | 100 blocks | Downtime is measured over the last 100 blocks |
| `min_signed_per_window` | 50% | Miss **more than 50** of them and you are jailed |
| `downtime_jail_duration` | 10 minutes | Minimum time in jail |
| `slash_fraction_downtime` | 1% | Stake lost for downtime |
| `slash_fraction_double_sign` | 5% | Stake lost for double signing, plus a permanent ban |

With blocks every ~6–7 seconds, **about 5 to 6 minutes of downtime is enough to get jailed.** A check every 5 minutes is too slow: check every minute.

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

A small cron script that runs every minute and messages you when:

- the node stops producing new blocks (height not moving),
- `missed_blocks_counter` goes up,
- the validator is jailed or leaves the active set.

The [GenesisL1 Validator Monitor Bot](https://github.com/VickyPulsican/GenesisL1-validator-monitor-bot) is a full example of this pattern; change the binary, denom and RPC for LUXA. Keep the bot token in a separate `.env` file (`chmod 600`), never inside the script.

```bash
# crontab -e : every minute
* * * * * /root/luxa_monitor.sh >/dev/null 2>&1
```

> **Watch from a different server.** A monitor on the validator's own server goes silent exactly when that server dies. Run it on another machine, and point it at your node's RPC with a public RPC as fallback.

## Before any maintenance

- Plan restarts and upgrades to finish in **under 3 minutes**.
- Never reboot the validator server without watching the logs.
- Keep at least a few healthy peers: `n_peers` above 3.

Next: [8. Updates](08-updates.md)
