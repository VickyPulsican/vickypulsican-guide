# Redbelly Node

Step-by-step guide to run a **Redbelly Network mainnet** node (candidate / governor), based on the official operator guide and on nodes run on mainnet by **Vicky_Pulsican** since launch.

| | |
|---|---|
| Network | Redbelly mainnet (EVM compatible, DBFT consensus) |
| Software | `rbbc`, installed with the official `rbn-installer.run` |
| Token | `RBNT` (18 decimals) |
| Node roles | **Candidate** (keeps state) and **Governor** (runs consensus, picked at reconfiguration) |
| Access | Invite only: you must be an accepted Node Operator (Redbelly support portal + operator Discord) |
| Official | [redbelly.network](https://redbelly.network) · [Operator guide](https://vine.redbelly.network/nodes/operator-guide/) · [X](https://x.com/RedbellyNetwork) · [Telegram](https://t.me/redbellychat) · [Discord](https://discord.gg/b3hxTjQuWP) |

## Steps

1. [Requirements](01-requirements.md)
2. [Server, domain and firewall](02-server.md)
3. [Stake and register](03-register.md)
4. [Install and start](04-install.md)
5. [Verify](05-verify.md)
6. [Monitoring](06-monitoring.md)
7. [Maintenance: updates, SSL, logs, backups](07-maintenance.md)
8. [Troubleshooting](08-troubleshooting.md)

> **Downtime costs stake on Redbelly.** A node that misses more than 25 of 50 consensus rounds, or is inactive for more than 5 minutes, is jailed and loses 20% of its stake. Read [step 6](06-monitoring.md) before you go live.

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
