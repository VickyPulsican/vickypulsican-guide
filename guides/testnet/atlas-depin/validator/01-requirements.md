# 1. Requirements

The project does not publish minimum hardware for validators. What works for us on the testnet:

| | Recommended |
|---|---|
| CPU | 4+ cores |
| RAM | 8 GB+ |
| Disk | 100 GB+ NVMe (our node: ~16 GB after six weeks with default pruning) |
| OS | Ubuntu 22.04 / 24.04, x86-64 |
| Network | public IP, inbound TCP **26656** (P2P) |

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git wget jq make gcc build-essential tar unzip ufw
sudo ufw allow 22/tcp
sudo ufw allow 26656/tcp
sudo ufw enable
```

You need some **ATL** for self-bond and fees: ask the team in the Atlas DePIN Discord (testnet faucet).
