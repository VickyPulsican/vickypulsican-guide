# 8. Upgrades

Qubit changes its protocol through **hard forks**: from a fixed block, every node must run a release that knows the new rules. A node on an old release stops at the block before the switch.

## Protocol v3 (block 92,001)

The first live upgrade moves `qubit-testnet-1` from protocol **v2** to **v3** at block **92,001**. The switch happens by itself: you only need the new release installed **before** that block. v3 adds on-chain upgrade proposals and stake-weighted validator readiness, so later upgrades can be agreed on chain.

| | |
|---|---|
| Switch block | **92,001** (v2 rules up to 92,000) |
| Release | commit `88108cec4e9312047e5bdd35465208a2ce3f6210` of [qubit-chain](https://github.com/Qubit-Labs-Inc/qubit-chain) |
| Stays the same | your `validator.key`, bond, database (`--data-dir`) and genesis file |
| Official notes | [docs/UPGRADES.md](https://github.com/Qubit-Labs-Inc/qubit-chain/blob/main/docs/UPGRADES.md) · announcements on [Discord](https://discord.gg/QTYzNhs2M9) |

### 1. Build the new release (the node keeps running)

```bash
cd $HOME/qubit-chain && git fetch origin && git checkout 88108cec4e9312047e5bdd35465208a2ce3f6210
cargo build --release --locked -p qubit-node
./target/release/qubit-node --help | head -1
```

### 2. Swap only the binary

```bash
cp /usr/local/bin/qubit-node /usr/local/bin/qubit-node.v2      # keep the old one, only until the switch
systemctl stop qubit-node
install -m 755 target/release/qubit-node /usr/local/bin/qubit-node
systemctl start qubit-node
```

Do not touch the service file, the key or the data folder. The node is down for a few seconds only.

### 3. Check

```bash
sleep 30; systemctl is-active qubit-node
curl -s 127.0.0.1:12400/v1/upgrades | grep -oE '"(v3_activation|next_version|upgrade_required)": *[a-z0-9]+'
```

You want `active`, `v3_activation` **92001** and `upgrade_required` **false**. Before the switch `next_version` is 2; from block 92,001 it is 3.

### After the switch

- `curl -s 127.0.0.1:12400/v1/status` shows `"protocol_version": 3`.
- **Never put the old binary back** after block 92,001: a v2 node cannot follow the v3 chain. Delete `qubit-node.v2` once you are past the switch.
- If your node stopped at 92,000 with `WrongProtocolVersion` in the log, it was still on the old release: do steps 1 to 3 now; it continues from where it stopped.

## Later upgrades (v3 and on)

From v3, an upgrade is proposed on chain and validators signal that they run the new release. Once validators holding enough stake are ready, the switch block is scheduled. `GET /v1/upgrades` on your node shows the proposals, how much stake is ready and the next version. Follow Discord for each release, build it the same way, and check `upgrade_required` stays **false**.

> One key, one machine, also during upgrades: stop, swap, start on the **same** server. Never start a second node with the same key to "avoid downtime".
