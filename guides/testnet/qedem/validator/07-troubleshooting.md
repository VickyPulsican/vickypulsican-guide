# 7. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `sha256sum` not `OK` | wrong or broken download | download again; compare with the release's `SHA256SUMS` |
| `voting_power` stays 0 after create-validator | tx failed, or the node was created without `--consensus-key-algo ml_dsa_65` | `ownershipd-pq q tx <hash>`; if `validator.json` has no `mldsa65`, create the node again (new home) before validating |
| node never catches up | state sync found no snapshot | check `persistent_peers`, take a fresh `trust_height` / `trust_hash` (step 3), clear only `data/` and start again |
| `address already in use` at start | another node holds the port | use your own port range (step 3) |
| wrong EVM chain id in wallets | `evm-chain-id` left at default | set `16180339` in `app.toml`, restart |
| high memory | default IAVL cache | `iavl-cache-size = 100000` in `app.toml` |
| `UPGRADE NEEDED` in the log | a voted upgrade height was reached | see [Upgrades](08-upgrades.md) |
| jailed | more than half of the last 10,000 blocks missed | fix the cause, wait 10 minutes, then unjail (below) |

## Unjail

```bash
ownershipd-pq tx slashing unjail --from val --chain-id qedem-testnet-1 --keyring-backend file \
  --home $QHOME --node tcp://127.0.0.1:26657 --gas 300000 --gas-prices 10000000000aqdm -y
```

## Moving to another server

1. Stop the old node and make sure it **cannot** start again: `systemctl disable --now qedemd`.
2. Only after it has stopped, copy these two files from the old server to the same paths on the new one:
   - `$QHOME/config/priv_validator_key.json` (your signing key)
   - `$QHOME/data/priv_validator_state.json` (the last block you signed)
3. Start the new node.

The state file protects you from double signing. Always take it fresh from the **stopped** node, never from an older backup, and never reset it. Two nodes with one key at the same time = double signing.
