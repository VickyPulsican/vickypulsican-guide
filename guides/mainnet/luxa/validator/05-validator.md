# 5. Creating a validator

> Your node must be **fully synced** (`catching_up=false`) before this step.

## Wallet

```bash
# new wallet: write the seed phrase down on paper, offline
luxad keys add <wallet>

# or restore an existing one
luxad keys add <wallet> --recover

# address and balance
luxad keys show <wallet> -a
luxad q bank balances $(luxad keys show <wallet> -a)
```

Clear the shell history afterwards: `history -c && exec bash`

Fund the address with some LUXA (1 LUXA = `1000000uluxa`).

> **Foundation delegation:** LUXA runs a delegation program for validators. Read the official [validator guide](https://luxaecosystem.xyz/validator-guide) for how to apply and what is expected.

## Create the validator

Cosmos SDK 0.50 takes the validator details from a JSON file.

```bash
cat > $HOME/.luxa/validator.json <<EOF
{
  "pubkey": $(luxad comet show-validator),
  "amount": "1000000uluxa",
  "moniker": "<moniker>",
  "identity": "<keybase id, optional>",
  "website": "https://your-site",
  "security": "you@example.com",
  "details": "Short description of your validator",
  "commission-rate": "0.10",
  "commission-max-rate": "0.20",
  "commission-max-change-rate": "0.01",
  "min-self-delegation": "1"
}
EOF

luxad tx staking create-validator $HOME/.luxa/validator.json \
  --from <wallet> --chain-id luxa-1 \
  --gas auto --gas-adjustment 1.5 --gas-prices 0.025uluxa -y
```

Check it:

```bash
luxad q staking validator $(luxad keys show <wallet> --bech val -a) -o json | jq '.validator // . | {moniker: .description.moniker, status, jailed, tokens}'
```

> On Cosmos SDK 0.50 most `query` results are wrapped in a `validator` object. If a `jq` filter returns `null`, add `.validator`.

## Back up the keys (do this now)

Copy to an **offline** place (USB, password manager). Never to a public repo, a chat or a cloud note.

| What | Why |
|---|---|
| Seed phrase | Restores the wallet |
| `~/.luxa/config/priv_validator_key.json` | **Is** your validator |
| `~/.luxa/config/node_key.json` | Node identity (peer ID) |

> **Never run the same `priv_validator_key.json` on two machines at the same time.** Double signing on LUXA slashes **5%** of the stake and bans the validator forever (tombstone). When moving servers, stop and disable the old node first, then copy `priv_validator_key.json` **and** `~/.luxa/data/priv_validator_state.json` (the last block you signed) from the stopped node to the new one before starting it. Take the state file fresh from the stopped node, never from an older backup, and never reset it.

## Commission changes

Raise commission slowly and announce it first. Sudden jumps (for example to 100%) are seen as an attack on delegators.

```bash
luxad tx staking edit-validator --commission-rate 0.08 \
  --from <wallet> --chain-id luxa-1 --gas auto --gas-adjustment 1.5 --gas-prices 0.025uluxa -y
```

## Jailed?

Fix the cause, wait until the node is synced, then:

```bash
luxad tx slashing unjail --from <wallet> --chain-id luxa-1 \
  --gas auto --gas-adjustment 1.5 --gas-prices 0.025uluxa -y
```

The jail lasts at least **10 minutes**; `unjail` before that fails.

Next: [6. Public RPC node](06-public-rpc.md)
