# 3. Install with the Launcher

Humanode's official way to install the node is the **Humanode Launcher** (desktop app). It logs in to your VPS over SSH, installs `humanode-peer`, and starts it.

## Install the Launcher on your PC

Download it from [link.humanode.io/get-latest-launcher](https://link.humanode.io/get-latest-launcher) and install it.

## Connect to the VPS

1. Open the Launcher and press **Start Remotely**.
2. Enter the VPS **host** (IP or domain) and **username** (`root`).
3. Press **Connect**. If key login fails, use **More connection options → Auth Mode** to pick another method.

## Install mainnet

1. Select the **Mainnet** chain and press **Install**.
2. Wait for the progress bar to reach 100%. You land on the Home screen.

## Insert your mnemonic

1. Open **Settings → KEY MANAGEMENT → Insert mnemonic**.
2. Paste the mnemonic of your Humanode wallet account, or generate a new one here.
3. **Write it down offline** before you continue. Never paste it into a chat, a file on the server, or GitHub.

## Tunnel

The face scan app on your phone reaches the node through a tunnel. In **Settings**, pick the tunnel type:

- **Humanode tunnel** (built in, no account), or
- **ngrok**: create a free account on ngrok.com and paste your auth token.

## Start and sync

1. Go to the **Humanode** screen and press **Start the node**.
2. All indicators turn green and a **QR code** appears.
3. Open **Logs** and wait until the chain is fully synced (block numbers match the [explorer](https://explorer.humanode.io)). This can take a while.

Check on the VPS that the node runs:

```bash
pgrep -af "humanode-peer --base-path"
curl -s -H "Content-Type: application/json" \
  -d '{"id":1,"jsonrpc":"2.0","method":"system_health","params":[]}' \
  http://127.0.0.1:9944 | jq
```

`isSyncing: false` and a few peers means the node is ready.

Next: [Bioauth and session keys](04-bioauth.md)
