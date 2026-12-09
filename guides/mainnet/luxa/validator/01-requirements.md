# 1. Requirements

## Hardware

| | Minimum | Recommended |
|---|---|---|
| CPU | 4 cores | 8 cores |
| RAM | 8 GB | 16 GB |
| Disk | 200 GB NVMe | 500 GB NVMe |
| Network | 100 Mbit/s | 1 Gbit/s |

LUXA is a young chain, so the database is still small, but it grows every day. Plan for room.

> **Tips**
> - Keep the validator database on local **NVMe**. Slow or network storage can make a validator miss blocks, and LUXA jails quickly.
> - Run the validator and any public RPC on **different servers**.

## Operating system

Ubuntu 22.04 / 24.04.

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git wget htop tmux build-essential jq make lz4 gcc unzip
```

## Ports

| Port | Use | Open to the internet? |
|---|---|---|
| 26656 | P2P | **Yes** |
| 26657 | CometBFT RPC | No (localhost) |
| 1317 | REST API | No |
| 9090 | gRPC | No |

Running another Cosmos node on the same server? Change the ports in step 3.

Next: [2. Installation](02-installation.md)
