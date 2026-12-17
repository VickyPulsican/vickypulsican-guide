# NexaRail Validator

> **Archived (Dec 2026):** the NexaRail network was closed and Vicky_Pulsican no longer runs a NexaRail node. This guide is kept for reference only; its endpoints, peers and stake links may no longer work.

Step-by-step guide to run a **NexaRail mainnet** (`nexarail-mainnet-2`) validator, based on the official onboarding runbook and tested on mainnet by **Vicky_Pulsican**.

| | |
|---|---|
| Network | NexaRail mainnet · chain-id `nexarail-mainnet-2` (fresh chain since 2026-09-15; `mainnet-1` is retired) |
| Binary | `nexaraild` · genesis release + upgrade **`v0.1.1-mainnet2-fundsafety`** at height **990000**, from [Bookings-cpu/nexarail](https://github.com/Bookings-cpu/nexarail) |
| Stack | Cosmos SDK 0.47 · CometBFT 0.37 |
| Token | `NXRL` · base denom `unxrl` · 6 decimals (1 NXRL = 1,000,000 unxrl) |
| Block time | ~5 s |
| Official | [GitHub](https://github.com/Bookings-cpu/nexarail) · [Status page](https://bookings-cpu.github.io/nexarail-status/mainnet.html) · [Discord](https://discord.gg/F27gVHqeMH) |

## Steps

1. [Requirements](01-requirements.md)
2. [Installation](02-installation.md)
3. [Configure](03-configure.md)
4. [Sync and the 990000 upgrade](04-sync.md)
5. [Creating a validator](05-validator.md)
6. [Monitoring](06-monitoring.md)
7. [Updates](07-updates.md)
8. [Troubleshooting](08-troubleshooting.md)
9. [Delegate to Vicky_Pulsican](09-delegate.md)

> **The one trap on NexaRail:** a new node syncs from block 1 with the **genesis binary**, and must switch to `v0.1.1` **exactly at height 990000**, not before. Swapping early panics on every block and has jailed validators. [Step 4](04-sync.md) handles it automatically.

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
