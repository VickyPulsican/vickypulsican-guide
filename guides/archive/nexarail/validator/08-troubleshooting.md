# 8. Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| Panic or `wrong Block.Header.AppHash` below height 990000 | running `v0.1.1` too early | put the genesis binary back, restart, swap only at 990000 ([step 4](04-sync.md)) |
| Node stopped with `UPGRADE ... NEEDED` | upgrade height reached | install the new binary ([step 7](07-updates.md)) |
| `cannot execute binary file: Exec format error` | wrong architecture | use the `arm64` or `amd64` file matching `uname -m` |
| Genesis hash differs | wrong file | download again; it must be `d2d6933f…af54d62` |
| No peers | firewall or peers | `ufw allow 26656/tcp`, check `persistent_peers` |
| `insufficient fees` | gas price too low | `--gas-prices=0.001unxrl` (or higher) |
| Jailed | downtime | fix the node, wait 600 s, then `nexaraild tx slashing unjail --from=wallet --chain-id=nexarail-mainnet-2 --gas=auto --gas-adjustment=1.4 --gas-prices=0.001unxrl -y` |

Logs: `journalctl -u nexaraild -n 100 -o cat`
