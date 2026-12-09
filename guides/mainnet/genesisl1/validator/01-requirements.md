# 1. Requirements

## Hardware

| | Minimum | Recommended |
|---|---|---|
| CPU | 4 cores / 8 threads | 8 cores |
| RAM | 8 GB | 16 GB+ |
| Disk | 1 TB NVMe | 1 TB+ NVMe |
| Network | 100 Mbit/s both ways | 1 Gbit/s |

The chain data is large (650 GB+ after the on-chain Protein Data Bank mint) and keeps growing, so plan for **1 TB NVMe at least**.

> **Tips**
> - **Keep the validator database on local NVMe.** Slow or network storage adds disk latency, and a validator on it can miss blocks.
> - **Run the validator and the public RPC on different servers.** Public RPC traffic eats CPU and disk; keep the validator server for the validator.

## Operating system

Ubuntu 22.04 / 24.04 (any Debian-based OS works).

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl tar wget build-essential git make gcc liblz4-tool htop unzip jq ca-certificates rsync lz4 pv
```

## Swap (recommended)

```bash
sudo fallocate -l 8G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

## Ports

| Port | Use | Open to the internet? |
|---|---|---|
| 26656 | P2P | **Yes** |
| 26657 | CometBFT RPC | No (localhost; publish through a reverse proxy on an RPC node only) |
| 1317 | REST API | No |
| 9090 | gRPC | No |
| 8545 / 8546 | EVM JSON-RPC / WebSocket | No |

If the server already runs another Cosmos node, shift the ports (see [3. Configure](03-configure.md)).

Next: [2. Install](02-install.md)
