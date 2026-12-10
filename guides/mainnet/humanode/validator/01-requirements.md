# 1. Requirements

## Server

| | Minimum (official) |
|---|---|
| CPU | 4 cores |
| RAM | 4 GB |
| Disk | 240 GB SSD (NVMe better) |
| Network | 100 Mbps |
| OS | **Ubuntu 24.04 (amd64)**. Ubuntu 20.04 and 22.04 are no longer supported |
| Clock | Accurate time via NTP. Even small drift can make the node produce invalid blocks |

A Humanode node is light, so it can share a VPS with other nodes. Give it its own disk folder and keep an eye on free space.

## On your side

- A **PC or Mac** for the Humanode Launcher (it connects to the VPS over SSH). Windows works for the Launcher itself.
- A **phone with a camera** for the face scan (enroll and authenticate).
- An **SSH key** for the VPS (the Launcher finds and uses it).
- A **Humanode wallet account** (Talisman or Polkadot.js extension). Its mnemonic becomes your node's validator key.

## Rewards and fees

Validators are paid per epoch while they stay authenticated and online. Humanode is changing its validator fee and reward rules, so check the latest numbers in the [Telegram announcements](https://t.me/humanode) before you count on a figure.

Next: [Prepare the server](02-server.md)
