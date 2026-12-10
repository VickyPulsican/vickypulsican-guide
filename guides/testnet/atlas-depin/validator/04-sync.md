# 4. Sync

```bash
sudo systemctl start atlasd
journalctl -u atlasd -f -o cat
```

The node replays the chain from block 1 with `v0.1.0`. The chain started on 2026-10-31, so this takes a few hours.

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "height=\(.latest_block_height) catching_up=\(.catching_up)"'
curl -s localhost:26657/net_info | jq -r .result.n_peers
```

The node is ready when `catching_up` is `false`.
