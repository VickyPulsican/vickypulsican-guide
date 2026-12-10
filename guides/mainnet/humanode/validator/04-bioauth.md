# 4. Bioauth and session keys

Humanode does not use stake to pick validators. Each validator is one real person, proven with a face scan (**bioauth**). The scan is encrypted; only your mnemonic can unlock it.

The node must be **running and synced** before you start.

## First time: enroll

1. Scan the **QR code** from the Launcher with your phone. It opens the Humanode web app.
2. **Enroll**: follow the camera steps for the face scan.
3. **Rotate and set keys**: the web app offers this right after enrolling. Do it, it links the node's session keys to your account.
4. **Authenticate**: one more face scan.
5. Wait for the **next session**. Your account then shows up in the validator list and the logs show new blocks being produced.

## Check that you are a validator

Use [Polkadot.js Apps](https://polkadot.js.org/apps/) connected to Humanode, then **Developer → Chain state**:

| Check | Query | Expected |
|---|---|---|
| In the validator set | `session → validators()` | your address is in the list |
| Bioauth active | `bioauth → activeAuthentications()` | your address is in the list |
| Session keys | `session → nextKeys(your address)` | the same keys as your node; if not, run **set keys** in the web app again |

From the VPS you can read the bioauth expiry directly (time in milliseconds):

```bash
curl -s -H "Content-Type: application/json" \
  -d '{"id":1,"jsonrpc":"2.0","method":"bioauth_status","params":[]}' \
  http://127.0.0.1:9944 | jq
```

`Active` with an `expires_at` time means you are authenticated. `Inactive` means you need to authenticate again.

## Later: re-authenticate

Bioauth expires after a set time. Before it runs out, open the Launcher, scan the QR code and pass the face scan again. Also re-authenticate if the node was offline for more than one epoch.

The Telegram bot in [step 6](06-monitoring.md) warns you 24 hours before expiry.

Next: [Keep it running](05-keep-running.md)
