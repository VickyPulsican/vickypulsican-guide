# 8. Troubleshooting

Real issues from a Clarke setup and how they were fixed.

| Symptom | Cause | Fix |
|---|---|---|
| Wizard: `Insufficient balance ... 0.01 GEN (for gas)` | New owner wallet has no GEN | Ask the team for GEN (faucet needs mainnet ETH in the wallet) |
| `account send 10` sent `0.00000000000000001 GEN` | Amount without suffix = **wei** | Always write `10gen` |
| `docker ps` shows `0.0.0.0:4444->4444` | Compose publishes on all interfaces; Docker bypasses UFW | Bind to `127.0.0.1` ([Run](05-run.md)), then `docker compose up -d --force-recreate webdriver-container` |
| Doctor: `google: HTTP 404 — endpoint or model not found` | `gemini-2.5-flash` is closed to new users | Use `gemini-3.1-flash-lite` ([LLM](06-llm.md)) |
| Doctor: `google: HTTP 503` or `context deadline exceeded` | Google-side overload | Temporary. Keep another provider as primary |
| Doctor: `No LLM provider key is set` / health `genvm.llm: degraded` | No working LLM | Add a key and restart; node votes Timeout until fixed |
| Health still `degraded` after fixing LLM YAML | Status not re-checked yet | `systemctl restart genlayer` |
| Health `consensus.stake: warning (self_stake_below_minimum)` | Self-stake < 42,000 GEN | `validator-deposit`; no duties until fixed |
| Doctor: `incomplete precompile cache ... replay runs about 5x slower` | Precompile not finished | `./bin/genlayernode doctor fix` |
| Doctor: `node not reachable at .../health` | Node not running yet | Normal before `systemctl start genlayer` |
| `/status` (Deckard): `node is not linked to an account in the portal` | Portal ↔ registry mismatch | Link owner **or** operator wallet in the portal; if still unlinked, ask the team with proof (config addresses + portal screenshots) |
| Portal: `Running node not confirmed` in Epoch Zero | Health monitoring is paused during Epoch Zero | Wait for Epoch 1 |
| Monitor: `line 3: X: command not found` | Unquoted value with a space in the env file | `HOST_LABEL="My Server"` |
| Node folder moved | GenVM paths are absolute after setup | Run `python3 ./opt/genvm/current/bin/setup.py` in the new folder, update systemd + monitor paths |

## Useful commands

```bash
systemctl status genlayer --no-pager | head -6
journalctl -u genlayer -n 50 --no-pager
curl -s localhost:9153/health | python3 -m json.tool
genlayer staking validator-info <VALIDATOR_WALLET> --network testnet-clarke
genlayer account show --account <OPERATOR_NAME> --network testnet-clarke
```

## Moving the node to another disk

```bash
systemctl stop genlayer
cd /old/path/v0.6.1 && docker compose down
rsync -aHAX /old/path/ /opt/genlayer/
cd /opt/genlayer/v0.6.1 && python3 ./opt/genvm/current/bin/setup.py
sed -i 's|/old/path|/opt/genlayer|g' /etc/systemd/system/genlayer.service && systemctl daemon-reload
docker compose up -d webdriver-container
systemctl start genlayer
```

Check for leftovers before deleting the old copy:

```bash
grep -rl "/old/path" /etc/systemd/system /etc/cron.d /root 2>/dev/null || echo "no references"
```
