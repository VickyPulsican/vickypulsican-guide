# 5. Creating a validator

Only when the node is fully synced (`catching_up: false`).

## Wallet

```bash
mucoind keys add wallet
# write the mnemonic on paper, offline
mucoind keys show wallet -a        # muc1...
```

Restore instead: `mucoind keys add wallet --recover`. Fund the address with MUC (for example withdraw from Osmosis to your `muc1...` address).

```bash
mucoind q bank balances $(mucoind keys show wallet -a)
```

## Create the validator (Cosmos SDK 0.53: JSON file)

```bash
cat > $HOME/validator.json << JSON
{
  "pubkey": $(mucoind comet show-validator),
  "amount": "1000000umuc",
  "moniker": "YourMoniker",
  "identity": "",
  "website": "",
  "security": "",
  "details": "",
  "commission-rate": "0.05",
  "commission-max-rate": "0.20",
  "commission-max-change-rate": "0.01",
  "min-self-delegation": "1"
}
JSON

mucoind tx staking create-validator $HOME/validator.json \
  --from wallet --chain-id mucoin-1 \
  --gas auto --gas-adjustment 1.5 --gas-prices 0.0025umuc -y
```

`amount` is in `umuc` (1 MUC = 1,000,000 umuc). The network minimum commission is **5%**. Only the top 50 validators by stake are active.

## Check

```bash
mucoind q staking validator $(mucoind keys show wallet --bech val -a) -o json | jq -r '.validator // . | "status=\(.status) jailed=\(.jailed) tokens=\(.tokens)"'
```
