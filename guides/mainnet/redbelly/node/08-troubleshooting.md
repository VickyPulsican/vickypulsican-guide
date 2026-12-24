# 8. Troubleshooting

| Problem | Check | Fix |
|---|---|---|
| Service keeps restarting | `tail -50 /var/log/redbelly/rbn_logs/rbbc_logs_error.log` | Read the first error; usually certificate paths or permissions |
| TLS / certificate error | `ls -l /etc/redbelly/certs/<domain>/` | Files must exist and be readable by every user; copy the renewed certs ([step 7](07-maintenance.md)) |
| Node far behind the network | block height ([step 5](05-verify.md)), disk free `df -h /` | Free disk, check ports 1111 / 1888 are open from outside: `nc -vz <domain> 1888` from another server |
| No peers / stuck at start | firewall, DNS | `ufw status`, `nslookup <domain>` must give this server; Cloudflare must be grey cloud |
| `is_governor` missing in metrics | `curl -s localhost:8080/metrics \| head` | Node still starting, or metrics flags removed: reinstall with the official installer |
| Vote balance alert | monitor message | Send a little RBNT to the vote / signing address for gas |
| Governor but no superblock signatures, faulty downgrades | `grep -o -- '--bls.privKeyFile=[^ ]*' /etc/systemd/system/redbelly.service` | Add the BLS key flag and check the key matches the dApp ([step 4](04-install.md#since-coogee-the-bls-key-flag-important)) |
| Jailed | Redbelly notice / Discord | Fix the cause first, then contact support within 21 days to prove it was unintentional |
| Disk full | `du -sh /opt/redbelly/rbn /var/log/redbelly` | Rotate logs ([step 7](07-maintenance.md)), move other data off the disk |

Still stuck: ask in the Redbelly node operator Discord channel with the last 50 lines of the error log (remove any keys first).
