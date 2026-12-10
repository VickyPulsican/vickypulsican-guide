# 8. Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| Node stops with `UPGRADE "<name>" NEEDED` and does not restart | missing folder for that upgrade | build that tag into `cosmovisor/upgrades/<name>/bin/mucoind` ([step 7](07-updates.md)), restart |
| `BINARY UPDATED BEFORE TRIGGER` | a newer binary is running before its height | point `cosmovisor/current` back to the previous folder and restart |
| Genesis hash differs | wrong file | download again; must be `87ebb6ce…9e2e55` |
| No peers | firewall or peers | `ufw allow 26656/tcp`, check `persistent_peers` |
| `insufficient fees` | gas price too low | `--gas-prices 0.0025umuc` |
| `commission rate too low` | below network minimum | use at least `0.05` |
| Jailed | more than 100 missed of the last 2,000 blocks | fix the node, wait 600 s, then `mucoind tx slashing unjail --from wallet --chain-id mucoin-1 --gas auto --gas-adjustment 1.5 --gas-prices 0.0025umuc -y` |

Logs: `journalctl -u mucoind -n 100 -o cat`
