# 1. Requirements

| | |
|---|---|
| Server | Linux (Ubuntu 22.04/24.04), public IP address |
| CPU / RAM | 4+ cores, 8+ GB RAM is comfortable for the testnet |
| Disk | A few GB: each node keeps the newest 50,000 blocks (about three days), a little under 1 GB with a small validator set |
| Ports | **9400/tcp** gossip and **10400/tcp** RPC open to the world · **11400** metrics and **12400** read-only JSON API stay private (local only) |
| Build tools | Rust (stable, via rustup), `git`, `build-essential`, `pkg-config` |

Why 10400 should be open: other nodes download blocks from your RPC when they join or catch up, so the more nodes have it open, the less the network depends on a few. It is protected, not hidden: each address may have at most 16 requests at a time.

```bash
apt update && apt install -y git build-essential pkg-config curl
curl https://sh.rustup.rs -sSf | sh -s -- -y && source $HOME/.cargo/env
```

Firewall (keep SSH open first):

```bash
ufw allow 9400/tcp comment 'Qubit P2P'
ufw allow 10400/tcp comment 'Qubit RPC'
```

Check the ports are not already used by another node on the server: `ss -ltnp | grep -E ':(9400|10400|11400|12400)\b'` must print nothing.
