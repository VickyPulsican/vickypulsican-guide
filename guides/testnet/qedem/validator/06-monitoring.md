# 6. Monitoring

What to watch, and what it costs if you don't:

| Rule (testnet) | Effect |
|---|---|
| more than 5,000 of the last 10,000 blocks missed (~6.5 h offline) | **jailed** (at least 10 min) and 0.01% slashed |
| double signing | **5% slashed, removed for good** |
| unbonding | 21 days |
| validator set | at most 100, by stake |

## Quick checks

```bash
systemctl is-active qedemd
curl -s 127.0.0.1:26657/status | jq -r '.result.sync_info | "\(.latest_block_height) catching_up=\(.catching_up)"'
curl -s 127.0.0.1:26657/status | jq -r '.result.validator_info.voting_power'
curl -s 127.0.0.1:26657/net_info | jq -r '.result.n_peers'
journalctl -u qedemd -n 50 --no-pager
```

Healthy: service `active`, height rising, `catching_up=false`, voting power above 0, at least 1 peer.

## Telegram alert (cron every 5 minutes)

A height that stops for more than a few minutes catches most problems long before a jail. A minimal alert, run as root:

```bash
install -d -m 700 /opt/qedem-alert
read -rsp "Telegram bot token: " T; echo
read -rp  "Telegram chat id: " C
printf 'TG_BOT_TOKEN=%s\nTG_CHAT_ID=%s\nRPC=http://127.0.0.1:26657\n' "$T" "$C" > /opt/qedem-alert/env
chmod 600 /opt/qedem-alert/env; unset T C

cat > /opt/qedem-alert/check.sh <<'SH'
#!/usr/bin/env bash
. /opt/qedem-alert/env; S=/opt/qedem-alert/last
say(){ curl -s -m 10 "https://api.telegram.org/bot$TG_BOT_TOKEN/sendMessage" -d chat_id="$TG_CHAT_ID" --data-urlencode text="Qedem: $1" >/dev/null; }
st=$(curl -s -m 5 $RPC/status) || { say "node not answering"; exit; }
h=$(echo "$st" | jq -r .result.sync_info.latest_block_height); vp=$(echo "$st" | jq -r .result.validator_info.voting_power)
old=$(cat $S 2>/dev/null || echo 0); echo "$h" > $S
[ "$h" -gt "$old" ] || say "height stuck at $h"
[ "$vp" != 0 ] || say "voting power 0 (jailed or not in the set)"
SH
chmod 700 /opt/qedem-alert/check.sh
echo '*/5 * * * * root /opt/qedem-alert/check.sh' > /etc/cron.d/qedem-alert
```

The token is typed without showing on screen and lives only in `/opt/qedem-alert/env` (mode 600). Never put it in a repository or a chat.

Uptime of every validator since it joined: [explorer.innos.one/qedem-testnet/staking](https://explorer.innos.one/qedem-testnet/staking).
