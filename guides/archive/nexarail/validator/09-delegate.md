# 9. Delegate to Vicky_Pulsican

NexaRail has no web staking dashboard yet, so delegation is done with the `nexaraild` CLI. You do **not** need to run a node: a public RPC is enough.

| | |
|---|---|
| Validator | **Vicky_Pulsican** |
| Operator address | `nxrvaloper1qwq4wxanj7ky8m6eszaq0g5qt5hu4pu4qwva9u` |
| Commission | 10% |
| Chain | `nexarail-mainnet-2` |

## 1. Get the CLI and your wallet

Install `nexaraild` as in [step 2](02-installation.md) (the `v0.1.1` binary is enough), then add the wallet that holds your NXRL:

```bash
nexaraild keys add wallet --recover --keyring-backend file
nexaraild q bank balances $(nexaraild keys show wallet -a --keyring-backend file) --node http://5.161.72.48:26657
```

## 2. Delegate

Amounts are in **unxrl**: 1 NXRL = 1,000,000 unxrl. Example for **100 NXRL**:

```bash
nexaraild tx staking delegate nxrvaloper1qwq4wxanj7ky8m6eszaq0g5qt5hu4pu4qwva9u 100000000unxrl \
  --from wallet --keyring-backend file \
  --chain-id nexarail-mainnet-2 --node http://5.161.72.48:26657 \
  --gas auto --gas-adjustment 1.4 --gas-prices 0.001unxrl -y
```

Keep a little NXRL in the wallet for fees.

## 3. Check and claim rewards

```bash
W=$(nexaraild keys show wallet -a --keyring-backend file)
nexaraild q staking delegations $W --node http://5.161.72.48:26657
nexaraild q distribution rewards $W --node http://5.161.72.48:26657

# claim rewards
nexaraild tx distribution withdraw-rewards nxrvaloper1qwq4wxanj7ky8m6eszaq0g5qt5hu4pu4qwva9u \
  --from wallet --keyring-backend file --chain-id nexarail-mainnet-2 --node http://5.161.72.48:26657 \
  --gas auto --gas-adjustment 1.4 --gas-prices 0.001unxrl -y
```

To undelegate later: `nexaraild tx staking unbond nxrvaloper1qwq4wxanj7ky8m6eszaq0g5qt5hu4pu4qwva9u <amount>unxrl ...` with the same flags (tokens return after the unbonding period).

Questions: Telegram [@waqas_akram34](https://t.me/waqas_akram34) · Discord `vicky_pulsican`
