# 5. Create the validator

> Your node must be **fully synced** (`catching_up=false`) before this step.

## Wallet

GenesisL1 accounts are Ethereum-style keys (`eth_secp256k1`, coin type 60): the same wallet has a `genesis1…` address and a `0x…` address, and works in MetaMask and Keplr.

**New wallet** (write the 24 words down on paper, offline):

```bash
genesisd keys add <wallet> --keyring-backend os --algo eth_secp256k1
```

**Restore a wallet** from its seed phrase:

```bash
genesisd keys add <wallet> --recover --keyring-backend os --algo eth_secp256k1
```

The repo also has a helper: `sh utils/key/create.sh <wallet>`.

Clear the shell history afterwards: `history -c && exec bash`

Send some **L1** to the new address, then check:

```bash
genesisd keys show <wallet> -a
genesisd query bank balances $(genesisd keys show <wallet> -a)
```

## Create the validator

**Easiest:** the official wizard asks only for what it needs:

```bash
cd ~/genesis-crypto
sh setup/create-validator.sh <moniker> <wallet>
```

**By hand:**

```bash
genesisd tx staking create-validator \
  --amount=1000000000000000000el1 \
  --pubkey=$(genesisd tendermint show-validator) \
  --moniker="<moniker>" \
  --identity="<keybase id, optional>" \
  --website="https://your-site" \
  --details="Short description of your validator" \
  --security-contact="you@example.com" \
  --chain-id=genesis_29-2 \
  --commission-rate=0.05 \
  --commission-max-rate=0.20 \
  --commission-max-change-rate=0.01 \
  --min-self-delegation=1 \
  --gas=auto --gas-adjustment=1.5 --gas-prices=58000000000el1 \
  --from=<wallet>
```

`1000000000000000000el1` = 1 L1 (18 decimals). If the transaction runs out of gas, raise `--gas-adjustment`.

Check it on [ping.pub](https://ping.pub/genesisL1/staking) or:

```bash
genesisd query staking validator $(genesisd keys show <wallet> --bech val -a)
```

## Back up the keys (do this now)

Copy these to an **offline** place (USB, password manager). Never to a public repo, a chat or a cloud note.

| File | Why |
|---|---|
| Your 24-word seed phrase | Restores the wallet |
| `~/.genesis/config/priv_validator_key.json` | **Is** your validator. Lose it and you lose the validator |
| `~/.genesis/config/node_key.json` | Node identity (peer ID) |

> **Never run the same `priv_validator_key.json` on two machines at the same time.** Two copies signing = double sign = slashing and a permanent ban (tombstone). When moving the validator to a new server, **stop and disable the old node first**, then copy `priv_validator_key.json` **and** `~/.genesis/data/priv_validator_state.json` (the last block you signed) from the stopped node to the new one, then start it. Take the state file fresh from the stopped node, never from an older backup, and never reset it.

## Jailed?

If the validator is jailed for downtime, fix the cause, wait until synced, then:

```bash
genesisd tx slashing unjail --from <wallet> --chain-id genesis_29-2 \
  --gas=auto --gas-adjustment=1.5 --gas-prices=58000000000el1
```

Next: [6. Public RPC node](06-public-rpc.md)
