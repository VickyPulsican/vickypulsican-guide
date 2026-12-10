# 1. Requirements

The project does not publish minimum hardware. What works for us on mainnet:

| | Recommended |
|---|---|
| CPU | 4+ cores |
| RAM | 8 GB+ |
| Disk | 100 GB+ NVMe (the chain is small: ~16 GB with pruning after five months) |
| OS | Ubuntu 22.04 / 24.04, x86-64 |
| Network | public IP, inbound TCP **26656** (P2P) |

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git wget jq make gcc build-essential pkg-config libssl-dev tar clang unzip ufw
sudo ufw allow 22/tcp
sudo ufw allow 26656/tcp
sudo ufw enable
```

You also need some **MUC** for self-bond and fees (MUC trades on Osmosis through IBC).
