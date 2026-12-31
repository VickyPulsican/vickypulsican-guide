# Qedem Validator

Step-by-step guide to run a **Qedem testnet** (`qedem-testnet-1`) validator, written from the official validator guide and run on the testnet by **Vicky_Pulsican**.

| | |
|---|---|
| Network | Qedem testnet · `qedem-testnet-1` · EVM chain id `16180339` |
| Chain | Cosmos EVM + CometBFT. Validators sign with **ML-DSA-65** (NIST FIPS 204, post-quantum) |
| Binary | `ownershipd-pq`, from the official [GitHub releases](https://github.com/qedem-network/qedem/releases), checked by SHA-256 |
| Coin | QDM · denom `aqdm` (1 QDM = 10^18 aqdm) |
| Ports | 26656 P2P (open) · RPC, REST, gRPC, EVM JSON-RPC: local only |
| Official | [Website](https://qedem.org) · [GitHub](https://github.com/qedem-network/qedem) · [Validator guide](https://github.com/qedem-network/qedem/blob/main/docs/VALIDATOR_GUIDE.md) · [Explorer](https://explorer.qedem.net) · [Faucet](https://faucet.qedem.net) |

> **Testnet only.** Testnet QDM have no value and the software has not had an external audit yet. Binary versions, checksums and peers change with upgrades: when this guide and the [official validator guide](https://github.com/qedem-network/qedem/blob/main/docs/VALIDATOR_GUIDE.md) differ, the official guide wins. The Qedem team will never ask for your mnemonic, passphrase or key files.

## Steps

1. [Requirements](01-requirements.md)
2. [Install](02-install.md)
3. [Create and configure the node](03-configure.md)
4. [Run the node](04-run.md)
5. [Become a validator](05-validator.md)
6. [Monitoring](06-monitoring.md)
7. [Troubleshooting](07-troubleshooting.md)
8. [Upgrades](08-upgrades.md)

> **One key, one machine.** `priv_validator_key.json` signs your blocks. Never run it on two nodes at once: double signing is a **5% slash and a permanent removal** (tombstone).
