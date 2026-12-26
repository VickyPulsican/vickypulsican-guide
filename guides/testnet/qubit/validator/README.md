# Qubit Validator

Step-by-step guide to run a **Qubit testnet** (`qubit-testnet-1`) validator, written from the official repository and tested on the testnet by **Vicky_Pulsican**.

| | |
|---|---|
| Network | Qubit testnet · `qubit-testnet-1` |
| Chain | Its own post-quantum Layer 1 (not Cosmos, not EVM) |
| Binary | `qubit-node`, built from [Qubit-Labs-Inc/qubit-chain](https://github.com/Qubit-Labs-Inc/qubit-chain) |
| Ports | 9400 gossip (open) · 10400 RPC (open) · 11400 metrics (keep private) |
| Official | [GitHub](https://github.com/Qubit-Labs-Inc/qubit-chain) · [Run a node](https://github.com/Qubit-Labs-Inc/qubit-chain/blob/main/docs/RUN_A_NODE.md) · [Discord](https://discord.gg/AtBUpzhDuM) · [X](https://x.com/qubit_protocol) |

> **Testnet only.** The coins have no value, the network may be reset at any time, and the software has not been externally audited. The **chain id, genesis file and seed addresses** can change with a reset, so this guide never copies them: always take them from the official [Run a node](https://github.com/Qubit-Labs-Inc/qubit-chain/blob/main/docs/RUN_A_NODE.md) page.

## Steps

1. [Requirements](01-requirements.md)
2. [Build and install](02-install.md)
3. [Key and genesis](03-key-genesis.md)
4. [Run the node](04-run.md)
5. [Become a validator](05-validator.md)
6. [Monitoring](06-monitoring.md)
7. [Troubleshooting](07-troubleshooting.md)

> **One key, one machine.** Your `validator.key` is everything: balance, bond, unbond and rewards. There is no seed phrase, and nobody can recover the file. Never run the same key on two machines at once: two different votes for the same round mean a **5% slash and a permanent ban**.
