# 8. Updates

| Version | Height | Date | Notes |
|---|---|---|---|
| v2.0.0 | 720000 | 16 Dec 2026 | "Constellations", proposal #3. CosmWasm v2 (wasmd 0.54.10, wasmvm 2.2.9), SDK 0.50.15, CometBFT 0.38.27, IBC-Go 8.8.0. **current** |
| v1.0.0 | genesis | | |

Upgrades are proposed and voted on-chain. Follow the LUXA [Discord](https://discord.gg/uTFweju28M) validators channel and **vote** on every proposal with your validator.

## Upgrade steps

**Before the upgrade height**, download the release files (the running node is untouched) and check them:

```bash
V=<new-version>                  # the exact tag announced by the team
mkdir -p $HOME/luxa-$V && cd $HOME/luxa-$V
U=https://github.com/luxaecosystem/luxa-chain/releases/download/$V
for f in luxad libwasmvm.x86_64.so SHA256SUMS.txt; do curl -fLO $U/$f; done
sha256sum -c SHA256SUMS.txt --ignore-missing
chmod +x luxad && LD_LIBRARY_PATH=$PWD ./luxad version --long | grep -E '^(version|commit)'
```

**At the upgrade height** the log shows `UPGRADE "<name>" NEEDED at height …` and the node stops. Then:

```bash
sudo systemctl stop luxad
mkdir -p $HOME/luxa-backup
cp $(which luxad) /lib/libwasmvm.x86_64.so $HOME/luxa-backup/ 2>/dev/null
sudo install -m 755 luxad $(which luxad)
sudo install -m 755 libwasmvm.x86_64.so /lib/libwasmvm.x86_64.so && sudo ldconfig
luxad version && ldd $(which luxad) | grep wasmvm
sudo systemctl start luxad
journalctl -fu luxad -o cat
```

> If a release ships a new `libwasmvm`, replace the library **too**. A new binary with the old library crashes at start.

> Do not swap anything before the upgrade height, and always use the exact tag announced by the team.

> Be online at the upgrade time. LUXA jails after about 8 to 9 hours of missed blocks (window 5000), but every missed block still counts, so keep the swap quick.

## Optional: automatic swap at the halt

[`scripts/luxa_upgrade_watcher.sh`](scripts/luxa_upgrade_watcher.sh) waits for the `UPGRADE "<name>" NEEDED` log line, then stops the node, backs up the old binary and library, installs the new ones, checks the version and the library, starts the node and confirms new blocks, with Telegram messages at each step. Vicky_Pulsican used it for v2.0.0 on its validator and its public RPC node.

```bash
curl -fsSL -o $HOME/luxa_upgrade_watcher.sh https://raw.githubusercontent.com/VickyPulsican/vickypulsican-guide/main/guides/mainnet/luxa/validator/scripts/luxa_upgrade_watcher.sh
chmod +x $HOME/luxa_upgrade_watcher.sh
# set the release folder, name and height, then run it in tmux
tmux new -d -s luxa-up "NAME=<name> HEIGHT=<height> NEW=$HOME/luxa-<new-version> RPC=http://localhost:26657 ENV_FILE=/root/luxa_monitor.env $HOME/luxa_upgrade_watcher.sh"
tail -f /root/luxa_upgrade.log
```

It only reads the log until the halt; it never swaps early. If any check fails it leaves the node stopped and sends a ❌ alert.

Next: [9. Troubleshooting](09-troubleshooting.md)
