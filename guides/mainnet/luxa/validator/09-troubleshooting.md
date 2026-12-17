# 9. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Other nodes slow down during `make install` | The build uses every core | Build with `CPUQuota=200%` and `GOMAXPROCS=2` ([step 2](02-installation.md)) |
| `jq` prints `null` | SDK 0.50 wraps query results (`.validator`, `.val_signing_info`) | Use `.validator.jailed`, or `.validator // .` as in the examples |
| `wrong Block.Header.AppHash` | Wrong binary or a corrupted state | Check `luxad version --long` (v2.0.0, `be7020e`) and `ldd $(which luxad) | grep wasmvm` (v2 library in `/lib`), then state sync again ([step 4](04-state-sync.md)) |
| `error loading shared library libwasmvm` or crash right after start on v2.0.0 | v2 binary with the old v1 library, or no library | Install `libwasmvm.x86_64.so` v2.2.9 from the release into `/lib`, `sudo ldconfig` ([step 2](02-installation.md)) |
| Node stuck at one height, log shows `iavl set error ... Value missing for key` | The node's database is missing data (seen on a node started from an old state sync) | Rollback does not fix it. Reset the data and state sync again ([step 4](04-state-sync.md)); the validator key and `priv_validator_state.json` stay |
| State sync: no snapshots found | The RPC has state-sync snapshots off | Use another RPC, or a snapshot from the community |
| Few or no peers | Old peer list | Refresh `persistent_peers` from the chain-registry ([step 3](03-configure.md)) |
| `catching_up` stays `true` | Slow disk or few peers | NVMe, more peers |
| Validator **jailed** | More than 4750 of the last 5000 blocks missed (~8–9 h down) | Fix the cause, wait 10 minutes and for sync, then `unjail` ([step 5](05-validator.md)) |
| `insufficient fees` | Gas price too low | `--gas-prices 0.025uluxa` |
| `address already in use` | Another node on the same port | Shift ports ([step 3](03-configure.md)) |
| `unjail` fails with "validator still jailed" | 10-minute jail not over | Wait and retry |

## Useful commands

```bash
journalctl -u luxad -n 100 --no-pager -o cat      # last log lines
luxad status 2>&1 | jq .sync_info                 # sync details
luxad q slashing params                           # current slashing rules
du -sh ~/.luxa/data                               # disk used
```

## Get help

- LUXA Discord: [discord.gg/uTFweju28M](https://discord.gg/uTFweju28M)
- LUXA Telegram: [t.me/LuxaCommunity](https://t.me/LuxaCommunity)
- Official repo: [luxaecosystem/luxa-chain](https://github.com/luxaecosystem/luxa-chain)

Back to [Overview](README.md)
