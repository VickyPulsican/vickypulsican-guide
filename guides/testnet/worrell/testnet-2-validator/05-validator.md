# 5. Creating a validator

Genesis validators of testnet-2 are bonded from block 1 and skip this step. Everyone else joins with `create-validator` once the node is synced.

## Wallet

```bash
worrelld keys add wallet
# write the mnemonic on paper, offline
worrelld keys show wallet -a        # worrell1...
```

## Tokens

The official faucet gives 100 WORRELL per address (`POST http://144.91.82.147:4500` with `{"address":"worrell1..."}`), but it is **closed at the moment**: check [t.me/worrellvalidators](https://t.me/worrellvalidators) for when it opens.

```bash
curl -s -X POST http://144.91.82.147:4500 -H 'Content-Type: application/json' -d "{\"address\":\"$(worrelld keys show wallet -a)\"}"
worrelld q bank balances $(worrelld keys show wallet -a)
```

## Create the validator

```bash
cat > $HOME/validator.json << JSON
{
  "pubkey": $(worrelld comet show-validator),
  "amount": "95000000uworrell",
  "moniker": "YourMoniker",
  "identity": "",
  "website": "",
  "security": "",
  "details": "",
  "commission-rate": "0.05",
  "commission-max-rate": "0.20",
  "commission-max-change-rate": "0.01",
  "min-self-delegation": "1000000"
}
JSON

worrelld tx staking create-validator $HOME/validator.json --from wallet --chain-id worrell-testnet-2 \
  --gas auto --gas-adjustment 1.5 --gas-prices 0.025uworrell -y
```

`amount` is in `uworrell` (95 WORRELL here, leaving some for fees). The commission must be at least **5%**.

## Check

```bash
worrelld q staking validator $(worrelld keys show wallet --bech val -a) -o json | jq -r '.validator // . | "status=\(.status) jailed=\(.jailed) tokens=\(.tokens)"'
```
