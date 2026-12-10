# Humanode Validator

Step-by-step guide to run a **Humanode mainnet** validator (a "human node") on a Linux VPS, based on the official Humanode docs and on the node **Vicky_Pulsican** runs on mainnet.

| | |
|---|---|
| Network | Humanode mainnet (Substrate, EVM compatible) |
| Software | `humanode-peer`, installed and started with the **Humanode Launcher** (desktop app) over SSH |
| Token | `HMND` |
| How you become a validator | One human = one node. You pass a **face scan (bioauth)** with your phone, no stake needed |
| Keep in mind | Bioauth must be renewed from time to time, and a node that goes offline drops out of the validator list |
| Official | [humanode.io](https://humanode.io/) · [Docs](https://link.humanode.io/docs) · [Launcher guide](https://link.humanode.io/guide/launcher) · [Explorer](https://explorer.humanode.io) · [X](https://x.com/humanode_io) · [Telegram](https://t.me/humanode) · [Discord](https://discord.gg/Wva2HnZYXc) |

## Steps

1. [Requirements](01-requirements.md)
2. [Prepare the server](02-server.md)
3. [Install with the Launcher](03-launcher.md)
4. [Bioauth and session keys](04-bioauth.md)
5. [Keep it running (auto-restart)](05-keep-running.md)
6. [Monitoring (Telegram bot)](06-monitoring.md)
7. [Maintenance](07-maintenance.md)
8. [Troubleshooting](08-troubleshooting.md)

> **Save your mnemonic offline before anything else.** It is linked to your face scan. If you lose it you can never decrypt your biometric data again and you lose the ability to be a validator for good.

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
