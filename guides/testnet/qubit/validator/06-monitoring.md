# 6. Monitoring

Qubit's RPC is a custom binary format, so the easy source of truth is the node's own **metrics page** on `127.0.0.1:11400/metrics` (keep it private). The lines that matter:

| Metric | Meaning | Healthy |
|---|---|---|
| `qubit_finalized_height` / `qubit_live_height` | Finalized and live block | rising |
| `qubit_blocks_behind`, `qubit_syncing` | Lag behind peers | 0, 0 |
| `qubit_connected_peers` | Peers connected | 2 or more |
| `qubit_halted`, `qubit_finalization_stalled` | Chain stopped / not finalizing | 0, 0 |
| `qubit_is_validator` | Node runs as a validator | 1 |
| `qubit_validator_active{validator="<your id>"}` | Your validator is seated | 1 |
| `qubit_validator_jailed` / `qubit_validator_banned` | Jailed / banned | 0 |
| `qubit_validator_bonded_stake{validator="<your id>"}` | Your stake (base units, 10^18 per coin) | unchanged or rising |
| `qubit_slash_events_total` | Slashes on the network | unchanged |

Your validator id is the first 16 characters after `dsa=` in `qubit-node key export-pubkey --key-file /var/lib/qubit/node/validator.key`.

A small Telegram bot (cron every 5 minutes) that reads these lines and alerts when one is wrong is enough: node down, height not rising, halted or stalled, more than 20 blocks behind, no peers, your validator not active, jailed, banned, stake lower, or a new slash event. Keep the bot token in an environment file, never in a repository.
