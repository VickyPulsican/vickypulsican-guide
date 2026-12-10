# 1. Requirements

The project does not publish minimum hardware. What works for us on mainnet:

| | Recommended |
|---|---|
| CPU | 4+ cores |
| RAM | 8 GB+ |
| Disk | 200 GB NVMe (our node: ~45 GB after three months with default pruning) |
| OS | Ubuntu 22.04 / 24.04, x86-64 (an arm64 binary exists too) |
| Network | public IP, inbound TCP **26656** (P2P) |

Software: `curl`, `jq`, `lz4` and a firewall:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl jq lz4 ufw
sudo ufw allow 22/tcp
sudo ufw allow 26656/tcp
sudo ufw enable
```

You also need **NXRL** for self-bond and gas. New validators get a standard grant from the team (see [step 5](05-validator.md)).
