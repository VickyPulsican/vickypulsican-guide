# 4. Sync

```bash
sudo systemctl start mucoind
journalctl -u mucoind -f -o cat
```

The node replays the chain from block 1. At each upgrade height the running binary stops with `UPGRADE "<name>" NEEDED`, Cosmovisor switches `current` to `upgrades/<name>` and restarts. You do nothing.

Check progress and the active version:

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "height=\(.latest_block_height) catching_up=\(.catching_up)"'
curl -s https://rpc.mucoin.org/status | jq -r .result.sync_info.latest_block_height     # network height
readlink $HOME/.mucoin/cosmovisor/current                                              # active version
```

The node is ready when `catching_up` is `false` and `current` points to `upgrades/server-token-swap-v1`.
