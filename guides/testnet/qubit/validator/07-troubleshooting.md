# 7. Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `genesis check` prints another chain id | Wrong file, or the testnet was reset. Take the genesis and seeds again from the official page and check Discord. |
| `sync: cannot catch up yet` in the log | Old blocks are gone everywhere; the node needs a state copy that at least two of your listed peers agree on. List more seeds, or pass a fresh checkpoint: `qubit-node checkpoint <ip1>:10400,<ip2>:10400` then add `--checkpoint <height:hash>` to the service. |
| `qubit_connected_peers` stays 0 | Port 9400 closed (ufw or the provider's firewall), or wrong seed list. |
| Bonded but `validator_active` stays 0 | Wait for the next epoch; check `qubit-testnet.sh status`. The bond may be below the minimum (a little over 10,000). |
| `stat key file: No such file` | The service points to another key path than the one you created. Use the same folder everywhere. |
| Height stops at **92,000** and the log shows `WrongProtocolVersion` | Your node still runs the old (v2) release and cannot follow the v3 chain. Update it as in [Upgrades](08-upgrades.md); key and data stay as they are. |
| Moving to a new server | Stop and disable the old node **first** and make sure it can never start again, then start the new one with the same key. Never both at once (5% slash and a permanent ban). |
