> Synced from the [GenesisL1-validator-monitor-bot](https://github.com/VickyPulsican/GenesisL1-validator-monitor-bot) repository. Edit it there.

<p align="center">
  <img src="genesisl1-logo.png" width="180">
</p>

<h1 align="center">GenesisL1 Validator Monitor Bot</h1>

<p align="center">
A lightweight Telegram monitoring bot for GenesisL1 validators.
</p>


This bot sends regular status updates to Telegram and helps validators monitor node health, validator status, staking information, block sync, system resources, and live L1 price.

## Example Output

![GenesisL1 Validator Monitor](Bot%20Image.png)

## Features

* Node process status
* Sync status
* Validator active set status
* Voting power
* Self delegation
* Self stake value in USD
* Commission earned (unclaimed)
* Self rewards (unclaimed)
* Missed blocks counter (signing window)
* Live L1 price, 24h change, 24h volume, and market cap
* Chain block height
* Local node block height
* Blocks behind
* RPC port
* RAM usage
* CPU load
* Root disk usage
* Data disk usage
* VPS uptime
* Genesis service uptime
* Delegation change alerts (new delegation / undelegation)
* Telegram notifications every 5 minutes

## Requirements

* Ubuntu 22.04 or 24.04
* GenesisL1 node already installed and synced
* `genesisd` running as a systemd service
* Local RPC enabled
* Telegram bot token
* Telegram chat ID
* Wallet address
* Validator valoper address
* Validator valcons address (for the missed blocks counter)

## Install Dependencies

```bash
sudo apt update
sudo apt install curl jq cron -y
```

Verify:

```bash
curl --version
jq --version
```

## Telegram Bot Setup

Create a bot using Telegram BotFather.

Open Telegram and search:

```text
@BotFather
```

Run:

```text
/newbot
```

Save the bot token.

Then send `/start` to your new bot.

Get your Telegram chat ID:

```bash
curl -s "https://api.telegram.org/botYOUR_BOT_TOKEN/getUpdates"
```

Find:

```json
"chat":{"id":YOUR_CHAT_ID}
```

## Required Values

Before creating the script, prepare these values:

```bash
BOT_TOKEN="YOUR_BOT_TOKEN"
CHAT_ID="YOUR_CHAT_ID"
WALLET_ADDRESS="YOUR_WALLET_ADDRESS"
VALOPER_ADDRESS="YOUR_VALOPER_ADDRESS"
VALCONS_ADDRESS="YOUR_VALCONS_ADDRESS"
```

Wallet address example:

```text
genesis1xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

Validator address example:

```text
genesisvaloper1xxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

Validator consensus (valcons) address example:

```text
genesisvalcons1xxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

Get your valcons address (run on the validator server, use your own `--home` if different):

```bash
/root/go/bin/genesisd tendermint show-address
```

## Create Monitor Script

Create the script:

```bash
nano /root/genesis_monitor.sh
```

Paste this script:

```bash
#!/bin/bash

BOT_TOKEN="YOUR_BOT_TOKEN"
CHAT_ID="YOUR_CHAT_ID"

WALLET_ADDRESS="YOUR_WALLET_ADDRESS"
VALOPER_ADDRESS="YOUR_VALOPER_ADDRESS"
VALCONS_ADDRESS="YOUR_VALCONS_ADDRESS"

LOCAL_RPC="http://127.0.0.1:36657"
PUBLIC_RPC="https://genesisl1.rpc.utsa.tech"
SERVICE="genesisd"

LOCAL_HEIGHT=$(curl -s --max-time 10 "$LOCAL_RPC/status" | jq -r '.result.sync_info.latest_block_height // "0"')
PUBLIC_HEIGHT=$(curl -s --max-time 10 "$PUBLIC_RPC/status" | jq -r '.result.sync_info.latest_block_height // "0"')
CATCHING_UP=$(curl -s --max-time 10 "$LOCAL_RPC/status" | jq -r '.result.sync_info.catching_up' | tr -d '[:space:]')
NODE_TIME=$(curl -s --max-time 10 "$LOCAL_RPC/status" | jq -r '.result.sync_info.latest_block_time // "unknown"' | cut -d'T' -f2 | cut -d'.' -f1)

if [[ "$LOCAL_HEIGHT" =~ ^[0-9]+$ ]] && [[ "$PUBLIC_HEIGHT" =~ ^[0-9]+$ ]]; then
  BEHIND=$((PUBLIC_HEIGHT - LOCAL_HEIGHT))
else
  BEHIND="unknown"
fi

if systemctl is-active --quiet "$SERVICE"; then
  SERVICE_STATUS="✅ Running"
else
  SERVICE_STATUS="❌ Not Running"
fi

if [ "$CATCHING_UP" = "false" ]; then
  SYNC_STATUS="✅ Fully Synced"
elif [ "$CATCHING_UP" = "true" ]; then
  SYNC_STATUS="⏳ Syncing"
else
  SYNC_STATUS="⚠️ Unknown"
fi

CPU_LOAD=$(uptime | awk -F'load average:' '{print $2}' | xargs)
RAM_USAGE=$(free -m | awk '/Mem:/ {printf "%.1fGB/%.1fGB (%.1f%%)", $3/1024, $2/1024, ($3/$2)*100}')
DISK_ROOT=$(df -h / | awk 'NR==2 {print $3 "/" $2 " (" $5 ")"}')
DISK_DATA=$(df -h /data 2>/dev/null | awk 'NR==2 {print $3 "/" $2 " (" $5 ")"}')
UPTIME=$(uptime -p)
GENESIS_UPTIME_SECONDS=$(systemctl show genesisd --property=ActiveEnterTimestampMonotonic --value)
GENESIS_UPTIME_SECONDS=$(( ($(cut -d' ' -f1 /proc/uptime | cut -d'.' -f1) * 1000000 - GENESIS_UPTIME_SECONDS) / 1000000 ))
GENESIS_UPTIME="$(($GENESIS_UPTIME_SECONDS/86400))d $((($GENESIS_UPTIME_SECONDS%86400)/3600))h"
VALIDATOR_STATUS=$(/root/go/bin/genesisd query staking validator "$VALOPER_ADDRESS" --node tcp://127.0.0.1:36657 --output json 2>/dev/null | jq -r '.validator.status')
MISSED_BLOCKS=$(/root/go/bin/genesisd query slashing signing-info "$VALCONS_ADDRESS" --node tcp://127.0.0.1:36657 --output json 2>/dev/null | jq -r '.val_signing_info.missed_blocks_counter // "0"')
COMMISSION_RAW=$(/root/go/bin/genesisd query distribution commission "$VALOPER_ADDRESS" --node tcp://127.0.0.1:36657 --output json 2>/dev/null | jq -r '.commission.commission[0] // "0"' | sed 's/el1//')
COMMISSION_EARNED=$(awk "BEGIN {printf \"%.4f\", $COMMISSION_RAW/1000000000000000000}")

REWARDS_RAW=$(/root/go/bin/genesisd query distribution rewards "$WALLET_ADDRESS" --node tcp://127.0.0.1:36657 --output json 2>/dev/null | jq -r '.total[0] // "0"' | sed 's/el1//')
SELF_REWARDS=$(awk "BEGIN {printf \"%.4f\", $REWARDS_RAW/1000000000000000000}")
VOTING_POWER_RAW=$(/root/go/bin/genesisd query staking validator "$VALOPER_ADDRESS" --node tcp://127.0.0.1:36657 --output json 2>/dev/null | jq -r '.validator.tokens')
VOTING_POWER=$(awk "BEGIN {printf \"%'0.2f\", $VOTING_POWER_RAW/1000000000000000000}")
# Delegation Change Alert
LAST_DELEGATION_FILE="/root/.genesis_last_delegation"
CURRENT_DELEGATION=$(awk "BEGIN {printf \"%.2f\", $VOTING_POWER_RAW/1000000000000000000}")

if [ -f "$LAST_DELEGATION_FILE" ]; then
  LAST_DELEGATION=$(cat "$LAST_DELEGATION_FILE")

  DIFF=$(awk "BEGIN {printf \"%.2f\", $CURRENT_DELEGATION - $LAST_DELEGATION}")

  if (( $(awk "BEGIN {print ($DIFF > 0.01)}") )); then
    DELEGATION_ALERT="<pre>🎉 GenesisL1 Delegation Alert

✅ New Delegation Detected

Previous: $LAST_DELEGATION L1
Current:  $CURRENT_DELEGATION L1
Increase: +$DIFF L1

🤖 Powered by VickyPulsican</pre>"

    curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
      -d chat_id="${CHAT_ID}" \
      -d parse_mode="HTML" \
      --data-urlencode text="$DELEGATION_ALERT" >/dev/null

  elif (( $(awk "BEGIN {print ($DIFF < -0.01)}") )); then
    ABS_DIFF=$(awk "BEGIN {printf \"%.2f\", -1 * $DIFF}")

    DELEGATION_ALERT="<pre>⚠️ GenesisL1 Delegation Alert

❌ Undelegation Detected

Previous: $LAST_DELEGATION L1
Current:  $CURRENT_DELEGATION L1
Decrease: -$ABS_DIFF L1

🤖 Powered by VickyPulsican</pre>"

    curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
      -d chat_id="${CHAT_ID}" \
      -d parse_mode="HTML" \
      --data-urlencode text="$DELEGATION_ALERT" >/dev/null
  fi
fi

echo "$CURRENT_DELEGATION" > "$LAST_DELEGATION_FILE"

SELF_DELEGATION_RAW=$(/root/go/bin/genesisd query staking delegation "$WALLET_ADDRESS" "$VALOPER_ADDRESS" --node tcp://127.0.0.1:36657 --output json 2>/dev/null | jq -r '.delegation_response.balance.amount')
SELF_DELEGATION=$(awk "BEGIN {printf \"%.0f\", $SELF_DELEGATION_RAW/1000000000000000000}")
PRICE_JSON=$(curl -s --max-time 10 http://46.224.42.12:8585/price)

L1_PRICE_NUM=$(echo "$PRICE_JSON" | jq -r '.usd // 0')
L1_PRICE=$(awk "BEGIN {printf \"\$%.6f\", $L1_PRICE_NUM}")

CHANGE_24H=$(echo "$PRICE_JSON" | jq -r '.change_24h_pct // 0')
CHANGE_24H_FMT=$(awk "BEGIN {printf \"%.2f%%\", $CHANGE_24H}")

VOL_24H=$(echo "$PRICE_JSON" | jq -r '.vol_24h_usd // 0')
VOL_24H_FMT=$(awk "BEGIN {printf \"\$%'0.2f\", $VOL_24H}")

MCAP=$(echo "$PRICE_JSON" | jq -r '.mcap_usd // 0')
MCAP_FMT=$(awk "BEGIN {printf \"\$%'0.2f\", $MCAP}")

SELF_STAKE_VALUE=$(awk "BEGIN {printf \"\$%.2f\", $SELF_DELEGATION * $L1_PRICE_NUM}")
if [ "$VALIDATOR_STATUS" = "BOND_STATUS_BONDED" ]; then
  VALIDATOR_DISPLAY="✅ Active (Validator Set)"
else
  VALIDATOR_DISPLAY="⚠️ ${VALIDATOR_STATUS:-Unknown}"
fi

MESSAGE="<pre>               GenesisL1 Validator Stats

🟢 NODE & VALIDATOR
━━━━━━━━━━━━━━━━━━━━
Node Process:      $SERVICE_STATUS
Sync Status:       $SYNC_STATUS
Validator:         $VALIDATOR_DISPLAY

🏛️ STAKING
━━━━━━━━━━━━━━━━━━━━
Voting Power:      $VOTING_POWER L1
Self Delegation:   $SELF_DELEGATION L1
Self Stake Value:  $SELF_STAKE_VALUE
Commission Earned: $COMMISSION_EARNED L1
Self Rewards:      $SELF_REWARDS L1
L1 Price:          $L1_PRICE
24h Change:        $CHANGE_24H_FMT
24h Volume:        $VOL_24H_FMT
Market Cap:        $MCAP_FMT

⛓️ BLOCK INFO
━━━━━━━━━━━━━━━━━━━━
Chain Block:       $PUBLIC_HEIGHT
Node Block:        $LOCAL_HEIGHT
Blocks Behind:     $BEHIND
Missed Blocks:     $MISSED_BLOCKS / 10000
RPC Port:          36657

💻 SYSTEM RESOURCES
━━━━━━━━━━━━━━━━━━━━
RAM:               $RAM_USAGE
CPU Load:          $CPU_LOAD
Root Disk:         $DISK_ROOT
Data Disk:         ${DISK_DATA:-N/A}

⏰ TIME & UPTIME
━━━━━━━━━━━━━━━━━━━━
Last Block Time:   $NODE_TIME UTC
VPS Uptime:        $UPTIME
Genesis Uptime:    $GENESIS_UPTIME

🤖 Powered by VickyPulsican</pre>"
curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -d chat_id="${CHAT_ID}" \
 -d parse_mode="HTML" \
  --data-urlencode text="$MESSAGE" >/dev/null
```


Save:

```text
CTRL + O
Enter
CTRL + X
```

Make it executable:

```bash
chmod +x /root/genesis_monitor.sh
```

## Manual Test

Check syntax:

```bash
bash -n /root/genesis_monitor.sh
```

Run manually:

```bash
bash /root/genesis_monitor.sh
```

You should receive a Telegram message.

## Add Cron Job

Open crontab:

```bash
crontab -e
```

Add this line:

```bash
*/5 * * * * /bin/bash /root/genesis_monitor.sh >> /var/log/genesis_monitor.log 2>&1
```

Save and exit.

Verify cron:

```bash
crontab -l
```

Check logs:

```bash
tail -30 /var/log/genesis_monitor.log
```

## Useful Verification Commands

Check Genesis service:

```bash
systemctl status genesisd --no-pager
```

Check local RPC:

```bash
curl -s http://127.0.0.1:36657/status | jq '.result.sync_info'
```

Check public RPC:

```bash
curl -s https://genesisl1.rpc.utsa.tech/status | jq '.result.sync_info.latest_block_height'
```

Check validator status:

```bash
/root/go/bin/genesisd query staking validator YOUR_VALOPER_ADDRESS \
--node tcp://127.0.0.1:36657 \
--output json | jq '.validator.status'
```

Check self delegation:

```bash
/root/go/bin/genesisd query staking delegation \
YOUR_WALLET_ADDRESS \
YOUR_VALOPER_ADDRESS \
--node tcp://127.0.0.1:36657 \
--output json
```

## Troubleshooting

### No Telegram Message

Check bot token:

```bash
curl -s "https://api.telegram.org/botYOUR_BOT_TOKEN/getMe"
```

Check chat ID:

```bash
curl -s "https://api.telegram.org/botYOUR_BOT_TOKEN/getUpdates"
```

### Script Has Errors

Run:

```bash
bash -n /root/genesis_monitor.sh
```

### Node Block Is Not Updating

Check local RPC:

```bash
curl -s http://127.0.0.1:36657/status | jq '.result.sync_info'
```

### Validator Status Shows Unknown

Make sure your valoper address is correct:

```bash
/root/go/bin/genesisd keys show YOUR_KEY_NAME --bech val -a
```

### Missed Blocks Shows 0 or Wrong Value

Make sure `VALCONS_ADDRESS` is your validator consensus address (starts with `genesisvalcons`):

```bash
/root/go/bin/genesisd tendermint show-address
```

Test the query:

```bash
/root/go/bin/genesisd query slashing signing-info YOUR_VALCONS_ADDRESS \
--node tcp://127.0.0.1:36657 \
--output json | jq '.val_signing_info.missed_blocks_counter'
```

### Delegation Alerts

The script stores the last total delegation in `/root/.genesis_last_delegation` and sends an extra Telegram alert when it changes by more than 0.01 L1. The first run only saves the value, so no alert is sent.

### L1 Price Not Showing

The script uses this community API:

```text
http://46.224.42.12:8585/price
```

Test it manually:

```bash
curl -s --max-time 10 http://46.224.42.12:8585/price
```

## Security Notes

Never publish:

* Telegram bot token
* Private keys
* Validator private key
* Node key
* Seed phrase
* Server passwords

Your wallet address and valoper address are public, but your bot token should always remain private.

## Credits

Built for GenesisL1 validators.

Created by **Vicky_Pulsican**
GenesisL1 Validator & Node Operator

Special thanks to **@lesnik13utsa** for the excellent validator guides, explorer infrastructure, and continuous support for GenesisL1 node operators, and to **@VanPez** for providing the open-source L1 Price API used in this project.

Additional thanks to the GenesisL1 community members who shared ideas, feedback, testing results, and suggestions that helped improve this monitoring bot.

