# 1. Requirements

Official testnet recommendation:

| Resource | Testnet | Mainnet (planned) |
|---|---|---|
| OS | Ubuntu 24.04 LTS | Ubuntu 24.04 LTS |
| CPU | 2 vCPU | 4+ vCPU |
| RAM | 8 GB | 16 GB+ |
| Disk | 100 GB SSD | 500 GB+ NVMe |
| Network | public IP, inbound TCP **26656** | dedicated public IP |

Our testnet-2 node uses ~25 GB after one month with default pruning.

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl jq lz4 ufw
sudo ufw allow 22/tcp
sudo ufw allow 26656/tcp
sudo ufw enable
```
