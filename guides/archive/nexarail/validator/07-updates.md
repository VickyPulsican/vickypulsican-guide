# 7. Updates

Upgrades are announced as GitHub releases on [Bookings-cpu/nexarail](https://github.com/Bookings-cpu/nexarail/releases) and in Discord, usually with a governance proposal and an **upgrade height**.

The safe pattern (from the v0.1.1 release notes):

1. Keep running the current binary.
2. Download the new binary and check its SHA256 against `SHA256SUMS`. **Do not install it yet.**
3. Wait until the node halts at the upgrade height (`UPGRADE "..." NEEDED at height: <h>` in the logs).
4. Stop, replace, start:

```bash
sudo systemctl stop nexaraild
cp nexaraild-new $HOME/go/bin/nexaraild
sudo systemctl start nexaraild
journalctl -u nexaraild -f -o cat
```

The watcher from [step 4](04-sync.md) works for any upgrade: change `990000` and the binary path.

Check a proposal: `nexaraild q gov proposal <id>`
