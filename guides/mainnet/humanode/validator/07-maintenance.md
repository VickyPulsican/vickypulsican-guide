# 7. Maintenance

## Updates

New `humanode-peer` versions are announced in [Telegram](https://t.me/humanode) and [Discord](https://discord.gg/Wva2HnZYXc). The Launcher installs them:

1. `/root/humanode_bioauth_mode.sh on` (pauses the watchdog, stops the node).
2. In the Launcher, apply the update the Home screen offers, then **Start the node**.
3. Wait for sync, check `bioauth_status` (re-authenticate if needed).
4. `/root/humanode_bioauth_mode.sh off`.

## Reboot of the VPS

Nothing to do by hand: after boot, cron runs the watchdog, it waits for the data disk (if set) and starts the node with the saved command. You get a "watchdog restarted it" message. If the node was down for more than one epoch, re-authenticate.

## Logs

The watchdog writes the node output to `/root/humanode-node.log` and empties it when it passes 500 MB.

```bash
tail -f /root/humanode-node.log
```

## Disk

```bash
df -h
du -sh /data/humanode 2>/dev/null
```

## Backups

| What | Where | How |
|---|---|---|
| Mnemonic (validator key) | your offline notes only | written down at step 3 |
| Node key | inside the node's `--base-path` (see `/root/.humanode_cmd`) | optional encrypted offline copy |
| Scripts and env names | this guide | re-download |

Never commit the mnemonic, `humanode_monitor.env` or keystore files to GitHub.

## Moving to a new server

1. Stop the old node for good (`/root/humanode_bioauth_mode.sh on`, then remove its cron lines).
2. Set up the new server with steps 2 and 3, insert the **same mnemonic**, sync.
3. Authenticate again and run **set keys** in the web app, since the new node has new session keys.

Next: [Troubleshooting](08-troubleshooting.md)
