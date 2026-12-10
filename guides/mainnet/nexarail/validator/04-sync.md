# 4. Sync and the 990000 upgrade

No public state sync or snapshot exists for `nexarail-mainnet-2` yet, so the node replays the chain from block 1. The chain is young, so this is quick.

The genesis binary stops by itself at **height 990000** with a log line like `UPGRADE "..." NEEDED at height: 990000`. At that moment the binary must be swapped to `v0.1.1`. **Never earlier**: `v0.1.1` panics on every block below 990000.

## Automatic swap (recommended)

This watcher waits for the halt message, then swaps the binary and restarts:

```bash
cat > $HOME/nexarail-upgrade-990000.sh << 'WATCH'
#!/bin/bash
NEW=$HOME/nexarail-bin/nexaraild-v0.1.1
BIN=$HOME/go/bin/nexaraild
START=$(date '+%F %T')
echo "watching for the 990000 halt since $START"
until journalctl -u nexaraild --since "$START" --no-pager 2>/dev/null | grep -q 'NEEDED at height: 990000'; do sleep 10; done
systemctl stop nexaraild
cp "$NEW" "$BIN"
systemctl start nexaraild
echo "$(date '+%F %T') swapped to $($BIN version 2>&1 | head -1)"
WATCH
chmod +x $HOME/nexarail-upgrade-990000.sh
```

Run it as **root** (it uses `systemctl` and `journalctl`). Start the node, then the watcher in `screen` so it keeps running after you log out:

```bash
sudo apt install -y screen
sudo systemctl start nexaraild
screen -S nxrl-upgrade -dm bash -c "$HOME/nexarail-upgrade-990000.sh > $HOME/nexarail-upgrade.log 2>&1"
```

## Watch progress

```bash
journalctl -u nexaraild -f -o cat
curl -s localhost:26657/status | jq -r '.result.sync_info | "height=\(.latest_block_height) catching_up=\(.catching_up)"'
cat $HOME/nexarail-upgrade.log       # shows "swapped to ..." once 990000 is passed
```

The node is ready when `catching_up` is `false`. Compare the height with the [status page](https://bookings-cpu.github.io/nexarail-status/mainnet.html).

> Already past 990000 (for example after restoring data from another node)? Then simply use `v0.1.1`: `cp $HOME/nexarail-bin/nexaraild-v0.1.1 $HOME/go/bin/nexaraild`.
