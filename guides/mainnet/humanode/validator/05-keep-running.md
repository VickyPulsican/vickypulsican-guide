# 5. Keep it running (auto-restart)

The Launcher starts `humanode-peer` as a normal process, not as a system service. If the node crashes or the VPS reboots, nothing starts it again until you open the Launcher. A missed epoch takes you out of the validator list.

Vicky_Pulsican solves this with a small **watchdog** that runs every minute from cron:

- While the node runs, it saves the exact command line the Launcher used.
- When the node is gone, it starts it again with that same command and sends a Telegram message.
- A **maintenance switch** pauses it while you use the Launcher for bioauth, so the two never start two nodes.

## Install

```bash
curl -fsSL -o /root/humanode_watchdog.sh \
  https://raw.githubusercontent.com/VickyPulsican/vickypulsican-guide/main/guides/mainnet/humanode/validator/scripts/humanode_watchdog.sh
curl -fsSL -o /root/humanode_bioauth_mode.sh \
  https://raw.githubusercontent.com/VickyPulsican/vickypulsican-guide/main/guides/mainnet/humanode/validator/scripts/humanode_bioauth_mode.sh
chmod +x /root/humanode_watchdog.sh /root/humanode_bioauth_mode.sh
```

Both scripts read `/root/humanode_monitor.env`, the same file as the bot in [step 6](06-monitoring.md). Create it now if you have not:

```bash
cat > /root/humanode_monitor.env <<'EOF'
BOT_TOKEN="123456:ABC..."      # from @BotFather
CHAT_ID="123456789"            # your Telegram chat id
NODE_NAME="My-Humanode"
DATA_MOUNT=""                  # e.g. /data if the node data is on an extra disk, else empty
EOF
chmod 600 /root/humanode_monitor.env
```

## Save the command once

With the node running (started by the Launcher), run the watchdog by hand once:

```bash
/root/humanode_watchdog.sh
cat /root/.humanode_cmd
```

You should see the `humanode-peer --base-path ...` command, one argument per line.

## Cron

```bash
(crontab -l 2>/dev/null; echo "* * * * * /root/humanode_watchdog.sh >/dev/null 2>&1") | crontab -
```

## Bioauth with the watchdog on

When it is time to re-authenticate:

```bash
/root/humanode_bioauth_mode.sh on      # pauses the watchdog and stops the node
```

Then in the Launcher: **Start the node → scan QR → face scan**. When done:

```bash
/root/humanode_bioauth_mode.sh off     # saves the Launcher's command and turns the watchdog back on
/root/humanode_bioauth_mode.sh status
```

Next: [Monitoring](06-monitoring.md)
