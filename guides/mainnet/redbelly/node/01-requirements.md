# 1. Requirements

## Hardware (official minimum)

| Component | Minimum |
|---|---|
| CPU | 8 cores, x86-64 |
| RAM | 16 GB (32 GB recommended if the server runs anything else) |
| Disk | 1 TB, NVMe SSD recommended |
| OS | Ubuntu 24.04.1 LTS or later |
| Network | 40 Mbps stable, round trip under ~200 ms to peers |

Source: [Redbelly technical specs](https://vine.redbelly.network/nodes/technical-specs/). A dedicated server is recommended. Our nodes run on 8 core / 32 GB NVMe servers next to other chains; the Redbelly data folder is about 75 GB.

## What you need before you start

| Item | Why |
|---|---|
| Accepted Node Operator invite | The installer and node registration are only available in the Redbelly support portal |
| A domain name (FQDN) | The node uses TLS; the certificate is issued for this name, e.g. `rbn.example.com` |
| **100,000 RBNT** stake | Every node must stake before registration ([staking](https://vine.redbelly.network/nodes/staking/)) |
| Two EVM addresses | **Reward address** (receives rewards, also the staking payee) and **vote / signing address** (its private key goes into the node). Keep a small RBNT balance on the signing address for gas |
| Discord account | For the node operator channel (support, upgrade notices) |
