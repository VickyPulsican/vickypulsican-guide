# 8. Updates

| Version | Height | Notes |
|---|---|---|
| v1.0.0 | genesis | current |

Upgrades are proposed and voted on-chain. Follow the LUXA [Discord](https://discord.gg/uTFweju28M) validators channel and **vote** on every proposal with your validator.

## Upgrade steps

**Before the upgrade height**, build the new binary into the repo folder (the running node is untouched):

```bash
cd ~/luxa-chain
git fetch --tags
git checkout <new-version>
make build                      # writes ./build/luxad
./build/luxad version --long | grep -E '^(version|commit)'
```

**At the upgrade height** the log shows `UPGRADE "<name>" NEEDED at height …` and the node stops. Then:

```bash
sudo systemctl stop luxad
cp ~/luxa-chain/build/luxad $(which luxad)
luxad version
sudo systemctl start luxad
journalctl -fu luxad -o cat
```

> Be online at the upgrade time. LUXA jails after about 8 to 9 hours of missed blocks (window 5000), but every missed block still counts, so keep the swap quick.

> Do not start the new binary before the upgrade height, and always build the exact tag announced by the team.

Next: [9. Troubleshooting](09-troubleshooting.md)
