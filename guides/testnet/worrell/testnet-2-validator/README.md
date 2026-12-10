# Worrell Testnet-2 Validator

Step-by-step guide to run a **Worrell testnet-2** (`worrell-testnet-2`) validator, based on the official Worrell documentation and run on the testnet by **Vicky_Pulsican** as a genesis validator.

| | |
|---|---|
| Network | Worrell testnet-2 · chain-id `worrell-testnet-2` · started 2026-11-10 08:00 UTC (testnet-1 closed 2026-11-24) |
| Binary | `worrelld` **v0.2.1** from height **534400** (upgrade of 11 Dec 2026), `v0.2.0` before, prebuilt from [worrellchain/worrell](https://github.com/worrellchain/worrell/releases) |
| Stack | Cosmos SDK 0.53.9 · CometBFT 0.38.27 · IBC-Go v10 |
| Token | `WORRELL` · base denom `uworrell` · 6 decimals |
| Block time | ~5–6 s |
| Validator set | max 100 · min commission 5% · unbonding 3 days |
| Official | [worrellchain.com](https://worrellchain.com) · [Network guide](https://github.com/worrellchain/networks/tree/main/worrell-testnet-2) · [Validator guide](https://github.com/worrellchain/worrell/blob/main/docs/RUNNING-A-NODE.md) · [Telegram](https://t.me/worrellvalidators) |

## Steps

1. [Requirements](01-requirements.md)
2. [Installation](02-installation.md)
3. [Configure](03-configure.md)
4. [State sync and run](04-sync.md)
5. [Creating a validator](05-validator.md)
6. [Monitoring](06-monitoring.md)
7. [Updates](07-updates.md)
8. [Troubleshooting](08-troubleshooting.md)

> **Jail on Worrell lasts 12 hours.** Downtime jail is mild on stake (0.01%) but takes the validator out of the set for half a day. Read [step 6](06-monitoring.md).

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
