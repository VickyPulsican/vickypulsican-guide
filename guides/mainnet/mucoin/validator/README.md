# MuCoin Validator

Step-by-step guide to run a **MuCoin mainnet** (`mucoin-1`) validator, based on the official repository and tested on mainnet by **Vicky_Pulsican**.

| | |
|---|---|
| Network | MuCoin mainnet · chain-id `mucoin-1` · genesis 2026-07-15 |
| Binary | `mucoind` **v0.10.0** (current), built from [dasgrid/mucoin](https://github.com/dasgrid/mucoin) |
| Stack | Cosmos SDK 0.53 · CometBFT 0.38 · IBC-Go v10 (IBC with Osmosis) |
| Token | `MUC` · base denom `umuc` · 6 decimals · address prefix `muc` |
| Block time | ~10 s |
| Validator set | max 50 · min commission 5% · unbonding 7 days |
| Validator | **Vicky_Pulsican** · 5% · [Stake](https://mucoin.org/staking?validator=mucvaloper1gjyc6xz6n5z26zdw0l60ynlt57uek7ak3d5pfm) |
| Official | [mucoin.org](https://mucoin.org) · [GitHub](https://github.com/dasgrid/mucoin) · RPC `https://rpc.mucoin.org` · REST `https://rest.mucoin.org` |

## Steps

1. [Requirements](01-requirements.md)
2. [Installation (all versions, with Cosmovisor)](02-installation.md)
3. [Configure](03-configure.md)
4. [Sync](04-sync.md)
5. [Creating a validator](05-validator.md)
6. [Monitoring](06-monitoring.md)
7. [Updates](07-updates.md)
8. [Troubleshooting](08-troubleshooting.md)

> **Downtime is expensive on MuCoin.** The validator must sign **95%** of the last **2,000 blocks**: missing just **100 blocks** (~17 minutes at 10 s) jails it and slashes **1%** of its stake. Read [step 6](06-monitoring.md) before you go live.

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
