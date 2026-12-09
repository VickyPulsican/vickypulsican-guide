# 1. Requirements

## Server

| | Recommended (official) |
|---|---|
| CPU | 8 cores, **AMD64 only** |
| RAM | 16 GB (+ swap) |
| Disk | 128 GB **SSD/NVMe** |
| Network | 100 Mbps |
| OS | 64-bit Linux (this guide: Ubuntu 24.04) |
| GPU | Not needed (unless you run an LLM locally) |

## Software

```bash
apt update
apt install -y musl python3 tmux curl wget
docker --version && docker compose version   # install Docker if missing
```

`cosign` (to verify the release signature):

```bash
curl -LO https://github.com/sigstore/cosign/releases/latest/download/cosign-linux-amd64
install -m 755 cosign-linux-amd64 /usr/local/bin/cosign && rm cosign-linux-amd64
cosign version
```

Node.js 22 + GenLayer CLI (on the machine where you create the wallet):

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt install -y nodejs
npm install -g genlayer@latest
genlayer --version
```

## Keys and tokens

| What | Where | Used for |
|---|---|---|
| **Conduit API key** | Conduit → Nodes → Create API key | Node ↔ GenLayer chain (RPC/WebSocket) |
| **LLM key** | Pearl key from the GenLayer team (ask Deckard), optional own key (e.g. Gemini) as fallback | Validating AI transactions |
| **Testnet GEN** | 42,000 self-stake from the team (ask Deckard) + a little for gas | Stake + transaction fees |
| **age key pair** | Generated on your server | Receiving the encrypted LLM key |

> The public faucet requires the wallet to hold some ETH on mainnet. A fresh wallet usually can't use it — ask the team for gas with your stake request.

## Portal + Telegram (do this first)

The GenLayer team supports validators through **Deckard**, a Telegram bot. Your stake, gas and LLM key all come through it.

### 1. Portal account

1. Sign in to the GenLayer Portal → **Validators**.
2. Fill the validator form (operator name, website, networks you run).

### 2. Telegram group with Deckard

1. In Telegram create a **new group** just for your validator (e.g. `MyValidator x GenLayer`).
2. Add **`@deckard_genlayer_bot`** to the group (check the username matches exactly).
3. In the Portal: Validators → **Link a Telegram group** → **Generate code** (shown once, expires in 48 h).
4. In the group send:

   ```
   /bind <code>
   ```

5. Deckard confirms the group is linked to your portal account. Direct messages to the bot are not supported — always use the group.

### 3. What to ask Deckard (in the group)

| You need | Send |
|---|---|
| Self-stake + gas | Your **owner** wallet address and a request for the 42,000 testnet GEN self-stake (mention the faucet needs mainnet ETH) |
| LLM key | Your **age public key** (`age1...`, see [LLM](06-llm.md)) and a request for an LLM key |
| Node check | `/status` — live health check of your validator |

> Only ever send **public** addresses and the `age1...` public key. Never a private key, keystore or password.

The team reviews requests by hand, so answers can take a few hours to a few days.

Next: [Wallet & stake →](02-wallet.md)
