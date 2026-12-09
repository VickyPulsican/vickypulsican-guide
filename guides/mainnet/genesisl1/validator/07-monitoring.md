# 7. Monitoring

A validator is only as good as how fast you notice a problem. GenesisL1 jails a validator for downtime, so alerts must reach your phone within minutes.

## Telegram alerts

Our open-source bot checks the node, the validator status and missed blocks, and messages you on Telegram:

**[GenesisL1 Validator Monitor Bot](https://github.com/VickyPulsican/GenesisL1-validator-monitor-bot)**: full setup guide in its README.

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
