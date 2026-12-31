# 1. Requirements

| | Minimum | What we use |
|---|---|---|
| CPU / RAM | 2 vCPU, 4 GB | shared server, node limited to 8 GB RAM with systemd |
| Disk | 80 GB SSD | NVMe. The node prunes, so it stays small |
| OS | Ubuntu 22.04, 24.04 or 26.04 (x86-64) | Ubuntu 24.04 |
| Network | always on, public IP, P2P port open | P2P open, everything else local |
| Stake | testnet QDM | gas from the faucet, stake from the team |

**Clock.** Block times and signatures depend on it:

```bash
timedatectl set-ntp true && timedatectl | grep -i synchronized
```

**SSH.** Use SSH keys and turn off password login (`PasswordAuthentication no` in `/etc/ssh/sshd_config`).

**Other nodes on the same server?** Qedem uses the standard Cosmos ports (26656, 26657, 1317, 9090, 8545). If another chain already holds them, give Qedem its own range: [step 3](03-configure.md) shows how. Check first:

```bash
ss -ltnp | grep -E ':(26656|26657|1317|9090|8545|8546)\b' || echo "standard ports free"
```
