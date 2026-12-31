# 8. Upgrades

Every upgrade is an on-chain vote. When it passes, the whole network switches at the same block. Watch the official channels linked on [qedem.org](https://qedem.org).

## Automatic (official tool)

The node fetches the voted binary ahead of time, checks its SHA-256 and switches at the upgrade block. As root:

```bash
git clone --depth 1 https://github.com/qedem-network/qedem /opt/qedem-tools
/opt/qedem-tools/scripts/validator/auto_upgrade.sh on        # restarts the node once
/opt/qedem-tools/scripts/validator/auto_upgrade.sh status
```

It never installs anything without a passed vote and never touches your keys. `off` goes back to manual.

## By hand

At the upgrade block the node stops by itself and logs `UPGRADE NEEDED`. Not before that:

```bash
systemctl stop qedemd
# download the new release and check its SHA-256 exactly as in step 2, then:
gunzip -c /tmp/ownershipd-pq.gz > /usr/local/bin/ownershipd-pq && chmod 755 /usr/local/bin/ownershipd-pq
systemctl start qedemd
journalctl -u qedemd -f
```

A late node misses blocks and is jailed after about 6.5 hours; the network goes on without it.

## Testnet validator reward

Qedem shares a pool of 3,000,000 QDM at mainnet among independent testnet validators that sign at least 95% of blocks, upgrade on time and never double sign. It is paid only if mainnet launches; the details are in the official validator guide.
