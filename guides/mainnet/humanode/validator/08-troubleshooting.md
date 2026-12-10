# 8. Troubleshooting

| Problem | Fix |
|---|---|
| Launcher cannot connect | Check `ssh root@IP` works from the same PC. Try **More connection options → Auth Mode** |
| QR code does not appear | Node not synced yet or tunnel down. Check **Logs**, then the tunnel setting (Humanode tunnel or ngrok token) |
| Face scan fails | Good light, plain background, phone at eye level, no glasses or cap. Try again |
| Not in `session → validators()` | Wait for the next session. Check `activeAuthentications()` and that `nextKeys` matches your node; if not, **set keys** again |
| `bioauth_status` is `Inactive` | Re-authenticate (step 4). Use `humanode_bioauth_mode.sh on` first if the watchdog is installed |
| Bot: "Block stuck" | `tail -100 /root/humanode-node.log`. Restart with `humanode_bioauth_mode.sh on`, start from the Launcher, then `off` |
| Bot: "Low peers" | Port 30333 open in `ufw`? Check `ufw status`, and the provider firewall |
| Watchdog: "saved command missing" | The node was never seen running. Start it from the Launcher and run `/root/humanode_watchdog.sh` once |
| Watchdog: "SAN/data not mounted" | Mount the disk (`mount -a`), check `/etc/fstab`. The watchdog starts the node on the next minute |
| Two nodes running | `pgrep -af humanode-peer`. Keep one: `humanode_bioauth_mode.sh on` stops all, then start once |
| Invalid blocks / clock warnings | `timedatectl` must show NTP active and the clock synchronized |

## Help

- Official docs: [link.humanode.io/docs](https://link.humanode.io/docs)
- [Discord](https://discord.gg/Wva2HnZYXc) · [Telegram](https://t.me/humanode)

Back to the [start](README.md)
