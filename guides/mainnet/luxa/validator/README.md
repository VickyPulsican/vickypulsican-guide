# LUXA Validator

Step-by-step guide to run a **LUXA mainnet** (`luxa-1`) validator and a public RPC node, tested on mainnet by **Vicky_Pulsican**.

| | |
|---|---|
| Network | LUXA mainnet · chain-id `luxa-1` |
| Binary | `luxad` **v2.0.0** (commit `be7020e`) + `libwasmvm` v2.2.9, from [luxaecosystem/luxa-chain](https://github.com/luxaecosystem/luxa-chain/releases/tag/v2.0.0). Live since block 720000 (16 Dec 2026) |
| Go | 1.25.0 |
| Stack | Cosmos SDK 0.50.15 · CometBFT 0.38.27 · wasmd 0.54.10 (CosmWasm v2) · IBC-Go 8.8.0 |
| Token | `LUXA` · base denom `uluxa` · 6 decimals (1 LUXA = 1,000,000 uluxa) |
| Validator | **Vicky_Pulsican** · `luxavaloper1y7jqye7t7v5s6aa2960s4xq4lqsy6glaseky77` · 10% · [Stake](https://explorer.luxaecosystem.xyz/luxa/staking/luxavaloper1y7jqye7t7v5s6aa2960s4xq4lqsy6glaseky77) |
| Official | [luxaecosystem.xyz](https://luxaecosystem.xyz) · [X](https://x.com/luxaecosystem) · [Telegram](https://t.me/LuxaCommunity) · [Discord](https://discord.gg/uTFweju28M) · [Explorer](https://explorer.luxaecosystem.xyz/luxa) |

## Public endpoints (Vicky_Pulsican)

Free to use, HTTPS, CORS enabled. Listed in the Cosmos chain-registry.

| Service | Endpoint |
|---|---|
| RPC | `https://luxa-rpc.vickypulsican.com` |
| REST API | `https://luxa-api.vickypulsican.com` |

## Steps

1. [Requirements](01-requirements.md)
2. [Installation](02-installation.md)
3. [Configure](03-configure.md)
4. [State sync and run](04-state-sync.md)
5. [Creating a validator](05-validator.md)
6. [Public RPC node](06-public-rpc.md)
7. [Monitoring](07-monitoring.md)
8. [Updates](08-updates.md)
9. [Troubleshooting](09-troubleshooting.md)

> **Downtime rules on LUXA:** the chain jails a validator that misses more than 95% of the last **5000 blocks** (about 8 to 9 hours down), with a 0.01% slash. Set by governance proposal #1 (Dec 2026). Read [step 7](07-monitoring.md) before you go live.

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
