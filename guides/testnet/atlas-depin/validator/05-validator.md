# 5. Creating a validator

Only when the node is fully synced.

## Wallet

```bash
atlasd keys add wallet
# write the mnemonic on paper, offline
atlasd keys show wallet -a        # atl1...
```

Ask for testnet ATL in the Atlas DePIN Discord with your `atl1...` address, then check:

```bash
atlasd q bank balances $(atlasd keys show wallet -a)
```

## Create the validator (Cosmos SDK 0.53: JSON file)

```bash
cat > $HOME/validator.json << JSON
{
  "pubkey": $(atlasd comet show-validator),
  "amount": "500000000uatl",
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

atlasd tx staking create-validator $HOME/validator.json \
  --from wallet --chain-id itineraria-1 \
  --gas auto --gas-adjustment 1.5 --gas-prices 0.0025uatl -y
```

`amount` is in `uatl` (500 ATL = `500000000uatl`); keep a little ATL for fees.

## Check

```bash
atlasd q staking validator $(atlasd keys show wallet --bech val -a) -o json | jq -r '.validator // . | "status=\(.status) jailed=\(.jailed) tokens=\(.tokens)"'
```
