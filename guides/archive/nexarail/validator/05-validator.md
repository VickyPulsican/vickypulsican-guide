# 5. Creating a validator

Only do this when the node is fully synced (`catching_up: false`).

## Wallet

```bash
nexaraild keys add wallet
# write the mnemonic on paper, offline. Never paste it anywhere.
nexaraild keys show wallet -a        # nxr1...
```

Restore an existing wallet instead: `nexaraild keys add wallet --recover`

## Get NXRL

New validators receive a standard grant of **600 NXRL** (500 self-bond + 100 gas). Post in the NexaRail Discord validator channel:

```text
Mainnet validator onboarding request
Moniker:          <your moniker>
Operator address: nxr1...
Self-bond target: 500 NXRL (default)
Gas budget:       100 NXRL
Total grant:      600 NXRL
Contact:          <Discord / email>
```

Check the balance: `nexaraild q bank balances $(nexaraild keys show wallet -a)`

## Create the validator

Amounts are in **unxrl**: 500 NXRL = `500000000unxrl` (eight zeros after the 5). Count them twice.

```bash
nexaraild tx staking create-validator \
  --amount=500000000unxrl \
  --pubkey=$(nexaraild tendermint show-validator) \
  --moniker="YourMoniker" \
  --identity="" \
  --website="" \
  --details="" \
  --chain-id=nexarail-mainnet-2 \
  --commission-rate=0.10 \
  --commission-max-rate=0.20 \
  --commission-max-change-rate=0.01 \
  --min-self-delegation=1 \
  --gas=auto --gas-adjustment=1.4 --gas-prices=0.001unxrl \
  --from=wallet -y
```

Wrong amount? Do not create again; top up with `delegate`:

```bash
nexaraild tx staking delegate $(nexaraild keys show wallet --bech val -a) <amount>unxrl \
  --from=wallet --chain-id=nexarail-mainnet-2 --gas=auto --gas-adjustment=1.4 --gas-prices=0.001unxrl -y
```

## Check

```bash
nexaraild q staking validator $(nexaraild keys show wallet --bech val -a) -o json | jq -r '"status=\(.status) jailed=\(.jailed) tokens=\(.tokens)"'
```

Your validator also appears on the [status page](https://bookings-cpu.github.io/nexarail-status/mainnet.html).
