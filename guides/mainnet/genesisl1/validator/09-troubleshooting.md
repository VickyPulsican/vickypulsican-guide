# 9. Troubleshooting

Common problems and how to fix them.

| Symptom | Cause | Fix |
|---|---|---|
| Validator **misses blocks now and then** | Slow disk (HDD or network storage) | Keep `~/.genesis/data` on local **NVMe** |
| Validator slows down when traffic is high | Public RPC on the same server | Run public RPC on a **separate** server ([step 6](06-public-rpc.md)) |
| `make` stops: *must be built with Go 1.23.12 to 1.25.x* | Go 1.26+ installed | `GOTOOLCHAIN=go1.23.12 make install` |
| `genesisd will not run` at start | Binary built with other Unicode tables (Go 1.27+) | Rebuild with Go 1.23.12 |
| Node stops with **app-hash mismatch** | Wrong binary / build for this height | Check `genesisd version --long` against the release tag and commit, rebuild from the tag |
| Node stopped with `UPGRADE … NEEDED` | Planned upgrade height reached | Follow [step 8](08-upgrades.md) |
| `catching_up` stays `true` for hours | Few peers, or far behind | Check peers (`net_info`), add the peers from the [README](README.md), or restore a fresh snapshot |
| Disk keeps filling up | `application.db` grows; pruned space is not returned to the disk | Pruning `custom` / 1000 slows it; to reclaim space, restore a fresh snapshot (plan downtime on a validator) |
| Disk full but data folder looks small | Logs: journald, syslog, Docker container logs | `journalctl --vacuum-size=1G`, `SystemMaxUse=2G` in journald, Docker log rotation (`max-size`) |
| `address already in use` | Another node on the same port | Shift ports ([step 3](03-configure.md)) |
| `genesisd status` connection refused | CLI uses the default port after a port change | Check `node = ` in `~/.genesis/config/client.toml` |
| Validator **jailed** | Downtime | Fix the cause, wait for sync, `genesisd tx slashing unjail …` ([step 5](05-validator.md)) |

## Useful commands

```bash
journalctl -u genesisd -n 100 --no-pager -o cat     # last 100 log lines
genesisd status 2>&1 | jq .sync_info                # sync details
curl -s localhost:26657/net_info | jq -r '.result.peers[].node_info.moniker'   # who you are connected to
du -sh ~/.genesis/data/*                            # what uses the disk
```

## Get help

- GenesisL1 Telegram: [t.me/Genesis_L1](https://t.me/Genesis_L1)
- Official repo: [GenesisL1/genesis-crypto](https://github.com/GenesisL1/genesis-crypto)
- Questions about this guide: open an issue in this repo

Back to [Overview](README.md)
