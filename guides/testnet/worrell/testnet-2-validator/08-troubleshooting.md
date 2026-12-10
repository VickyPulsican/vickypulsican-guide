# 8. Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| `BINARY UPDATED BEFORE TRIGGER! UPGRADE "v0.2.1"` | new binary started before height 534400 | put `v0.2.0` back until the height ([step 7](07-updates.md)) |
| Node stopped with `UPGRADE "..." NEEDED` | upgrade height reached | install the new binary ([step 7](07-updates.md)) |
| `could not add peers from persistent_peers field: invalid address` | malformed peer | use `peers.txt` as published ([step 3](03-configure.md)) |
| Genesis sha256 differs | wrong file | download again; must be `ed455566…f89a018a` |
| Queries go to the wrong node | custom ports | set `node` in `client.toml` ([step 3](03-configure.md)) |
| State sync stuck at "discovering snapshots" | RPC has no snapshot at that height | try another RPC pair from the network guide, or a trust height 1000 blocks back |
| `commission rate ... less than minimum` | below 5% | use `0.05` or more |
| Jailed | below 5% signed in 10,000 blocks | wait 12 h, then `worrelld tx slashing unjail --from wallet --chain-id worrell-testnet-2 --gas auto --gas-adjustment 1.5 --gas-prices 0.025uworrell -y` |

Logs: `journalctl -u worrelld -n 100 -o cat` · Help: [GitHub Discussions](https://github.com/worrellchain/worrell/discussions)
