# 8. Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| `wrong Block.Header.AppHash` | binary from a different commit than the network | build the announced tag (`v0.1.0` today), reset only if the team says so |
| Genesis hash differs | wrong file | download again; must be `dab3f837…02a297` |
| No peers | firewall or old list | `ufw allow 26656/tcp`, take the newest `peers.txt` |
| `go: go.mod requires go >= 1.25` | old Go | install Go 1.25+ ([step 2](02-installation.md)) |
| Jailed | signed less than 5% of the last 10,000 blocks | fix the node, wait 1 hour, then `atlasd tx slashing unjail --from wallet --chain-id itineraria-1 --gas auto --gas-adjustment 1.5 --gas-prices 0.0025uatl -y` |

Logs: `journalctl -u atlasd -n 100 -o cat`
