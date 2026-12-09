# GenLayer Clarke Validator — Setup Guide

A clean, tested, step-by-step guide to run a **GenLayer validator on Testnet Clarke** (node `v0.6.1`) on a Linux server, plus a Telegram monitoring bot.

> Written from a real Clarke deployment. Every command here was run on Ubuntu 24.04.
> Official reference: <https://docs.genlayer.com/validators/setup-guide>

## What you'll end up with

- A synced GenLayer validator running as a `systemd` service
- WebDriver (GenVM web module) in Docker, bound to localhost only
- LLM access with a **primary + fallback** provider
- A Telegram bot that alerts on problems and sends a daily report

## Steps

| # | Page | What you do |
|---|------|-------------|
| 1 | [Requirements](01-requirements.md) | Server, keys and tokens you need |
| 2 | [Wallet & stake](02-wallet.md) | Owner + operator accounts, register the validator |
| 3 | [Install](03-install.md) | Download, verify, GenVM setup |
| 4 | [Configure](04-config.md) | `config.yaml` for Clarke, secrets env file, operator key |
| 5 | [Run](05-run.md) | WebDriver, doctor, systemd service |
| 6 | [LLM providers](06-llm.md) | Pearl key (age-encrypted), Gemini fallback, priorities |
| 7 | [Monitoring](07-monitoring.md) | Telegram alerts + daily report |
| 8 | [Troubleshooting](08-troubleshooting.md) | Errors we hit and how we fixed them |

## Quick facts (Clarke)

| Item | Value |
|------|-------|
| Node version | `v0.6.1` |
| CLI network flag | `--network testnet-clarke` |
| Chain ID | `4221` |
| Consensus address | `0xA79dA7c238905fD0F10298cD579B0733ad1B1d0E` |
| Genesis block | `713692` |
| Minimum self-stake | `42,000 GEN` |
| Ports (local) | RPC `9151`, ops `9153`, admin `9155`, GenVM `3999`, WebDriver `4444` |

## Security notes

- The **owner** key holds your stake. Back it up and keep it off the server on mainnet.
- Only the **operator** keystore goes on the server.
- Never paste API keys, keystore passwords or private keys in chats or screenshots.
- Docker-published ports **bypass UFW** — bind WebDriver to `127.0.0.1` (see [Run](05-run.md)).

## Author

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
