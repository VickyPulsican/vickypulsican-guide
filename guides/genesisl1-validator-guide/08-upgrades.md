# 8. Upgrades

GenesisL1 upgrades are voted on-chain. At the upgrade height every node **stops by itself**; you then start it with the new binary.

## Upgrade history

| Plan | Height | Binary |
|---|---|---|
| plan_crypto | 7,400,000 | v1.0.0 (Evmos-fork → Cronos-fork) |
| v1.1.1 | 13,000,000 | v1.1.1 |
| v1.6.2 | 13,093,000 | v1.6.2 |
| v1.6.2.1 | 14,122,000 | **v1.6.2.1** (current) |

Watch for new proposals on [ping.pub](https://ping.pub/genesisL1/gov) and in the GenesisL1 Telegram, and **vote** on them with your validator.

## Three rules

1. **Do not run the new binary before the upgrade height.** It refuses earlier blocks, and the old binary refuses the upgrade block.
2. **Build from the published tag with Go 1.23.12 to 1.25.x.** A different build can stop your node with an app-hash mismatch.
3. **Read the release notes** in `upgrades/<version>/` of the repo: some upgrades need an extra step after the upgrade.

## Steps

**Before the height** (any time), build the new binary to a separate file so the running node is untouched:

```bash
cd ~/genesis-crypto
git fetch --tags
git checkout <new-version>
GOTOOLCHAIN=go1.23.12 make build          # writes ./build/genesisd
./build/genesisd version --long | grep -E '^(version|commit|go):'
```

**At the height**, the log shows `UPGRADE "<plan>" NEEDED at height …` and the node stops. Then:

```bash
sudo systemctl stop genesisd
cp ~/genesis-crypto/build/genesisd $(which genesisd)
genesisd version                          # new version
sudo systemctl start genesisd
journalctl -fu genesisd -o cat            # blocks should resume
```

The repo also has `sh setup/upgrade.sh` from the matching release, which does the same.

> Be at your computer at the upgrade time. A validator that stays down too long after the upgrade gets jailed.

## Cosmovisor (optional)

[Cosmovisor](https://docs.cosmos.network/main/build/tooling/cosmovisor) swaps the binary for you at the height. The release guides in `upgrades/<version>/VALIDATOR_GUIDE.md` cover it. If you use it, still check each release for manual post-upgrade steps.

Next: [9. Troubleshooting](09-troubleshooting.md)
