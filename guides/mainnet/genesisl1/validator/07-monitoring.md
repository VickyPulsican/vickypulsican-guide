# 7. Monitoring

A validator is only as good as how fast you notice a problem. GenesisL1 jails a validator for downtime, so alerts must reach your phone within minutes.

## Slashing (live parameters, checked 2026-12-11)

| Parameter | Value | Meaning |
|---|---|---|
| `signed_blocks_window` | 10,000 blocks | the window downtime is measured over |
| `min_signed_per_window` | 50% | miss more than 5,000 of the last 10,000 → jailed |
| `downtime_jail_duration` | 30 minutes | minimum time in jail |
| `slash_fraction_downtime` | 0.01% | stake lost for downtime |
| `slash_fraction_double_sign` | 5% | plus a permanent tombstone |

Check the live values any time: `genesisd q slashing params`. Never run the same `priv_validator_key.json` on two servers.

## Telegram monitor

This is the same bot we run on our own GenesisL1 validator: the **[GenesisL1 Validator Monitor Bot](../monitor-bot/README.md)** (code: [GenesisL1-validator-monitor-bot](https://github.com/VickyPulsican/GenesisL1-validator-monitor-bot)). Every 5 minutes it sends to Telegram:

- node process and sync status, chain vs node height, blocks behind
- validator in the active set or not, voting power, self delegation and its USD value
- live L1 price, 24h change, volume and market cap
- RAM, CPU, root and data disk, VPS and `genesisd` uptime

Full setup (BotFather token, chat id, wallet and `genesisvaloper` address, cron) is on its page: **[GenesisL1 Validator Monitor Bot](../monitor-bot/README.md)**. Keep the bot token out of public places and the script readable only by root (`chmod 700`).

## TenderDuty (optional)

[TenderDuty](https://github.com/blockpane/tenderduty) watches signing and missed blocks and has a small dashboard:

```bash
docker run -d --name tenderduty --restart unless-stopped \
  -p 127.0.0.1:8888:8888 \
  -v $HOME/tenderduty:/var/lib/tenderduty \
  ghcr.io/blockpane/tenderduty:latest
```

Bind the dashboard to `127.0.0.1` (as above) and open it through an SSH tunnel: `ssh -L 8888:127.0.0.1:8888 user@server`. A dashboard on a public port shows everyone your validator's state.

## Public endpoint checks

For RPC nodes, check the HTTPS endpoints from outside, not just the local port: [API Watchtower](https://github.com/VickyPulsican/api-watchtower).

## Quick health commands

```bash
# sync status
genesisd status 2>&1 | jq -r '.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'

# peers
curl -s localhost:26657/net_info | jq -r .result.n_peers

# is my validator jailed / bonded?
genesisd query staking validator <genesisvaloper...> -o json | jq -r '"jailed=\(.jailed // .validator.jailed) status=\(.status // .validator.status)"'

# logs
journalctl -fu genesisd -o cat
```

> **Tip:** a bot that runs on the same server it watches goes silent exactly when that server dies. Run at least one check from a **different** server, so a dead VPS still raises an alert.

> Keep logs from filling the disk: set `SystemMaxUse=2G` in `/etc/systemd/journald.conf`, then `sudo systemctl restart systemd-journald`.

Next: [8. Upgrades](08-upgrades.md)
