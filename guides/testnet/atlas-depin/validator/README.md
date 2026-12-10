# Atlas DePIN Validator

Step-by-step guide to run an **Atlas DePIN testnet** (`itineraria-1`) validator, based on the official repositories and tested on the testnet by **Vicky_Pulsican**.

| | |
|---|---|
| Network | Atlas DePIN testnet · chain-id `itineraria-1` · genesis 2026-10-31 |
| Binary | `atlasd` **v0.1.0**, built from [atlas-depin/atlas](https://github.com/atlas-depin/atlas) |
| Stack | Cosmos SDK 0.53 · CometBFT · IBC (Ignite scaffold) |
| Token | `ATL` · base denom `uatl` · 6 decimals · address prefix `atl` |
| Block time | ~5 s |
| Validator set | max 100 · unbonding 21 days |
| Official | [Networks repo](https://github.com/atlas-depin/networks) · [Discord](https://discord.gg/r3KPXrqK9D) |

Atlas DePIN is a storage network: the chain settles storage subscriptions, proofs and provider rewards. This guide covers the **validator**; storage providers are a separate role.

## Steps

1. [Requirements](01-requirements.md)
2. [Installation](02-installation.md)
3. [Configure](03-configure.md)
4. [Sync](04-sync.md)
5. [Creating a validator](05-validator.md)
6. [Monitoring](06-monitoring.md)
7. [Updates](07-updates.md)
8. [Troubleshooting](08-troubleshooting.md)

> **Downtime on Atlas:** the validator must sign at least **5%** of the last **10,000 blocks** (~14 hours at 5 s). Only a long outage (about 13 hours) jails it, for **1 hour**, with a tiny 0.001% slash. Double signing still costs **5%** and a tombstone. Details in [step 6](06-monitoring.md).

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
