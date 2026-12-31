# 5. Become a validator

## Account

As `qedem` (in a new shell set `MONIKER` and `QHOME` again):

```bash
ownershipd-pq keys add val --algo eth_secp256k1 --keyring-backend file --home $QHOME
```

- **Write the 24-word mnemonic on paper.** It is the only way to recover the account. Never paste it into a chat, a cloud file or a repository.
- The passphrase protects the key file on the server.

```bash
ownershipd-pq keys show val -a --keyring-backend file --home $QHOME            # cosmos1...
ownershipd-pq debug addr $(ownershipd-pq keys show val -a --keyring-backend file --home $QHOME)   # same account as 0x...
```

## Testnet QDM

- **Gas:** [faucet.qedem.net](https://faucet.qedem.net), 10 QDM a day, to the `0x...` address.
- **Stake:** apply on [qedem.org](https://qedem.org) or write to the team with your `cosmos1...` address and moniker. They send 1,100 testnet QDM: 1,000 to stake, 100 for gas.

## Create the validator

```bash
cat > $QHOME/validator.json <<EOF
{"pubkey": $(ownershipd-pq comet show-validator --home $QHOME),
 "amount": "1000000000000000000000aqdm",
 "moniker": "$MONIKER",
 "website": "",
 "details": "",
 "commission-rate": "0.10", "commission-max-rate": "0.20", "commission-max-change-rate": "0.01",
 "min-self-delegation": "1"}
EOF
grep -q mldsa65 $QHOME/validator.json && echo "ML-DSA-65 key OK" || echo "STOP: wrong key type, see step 3"
```

`amount` is 1,000 QDM; keep the rest for gas.

```bash
ownershipd-pq tx staking create-validator $QHOME/validator.json --from val \
  --chain-id qedem-testnet-1 --keyring-backend file --home $QHOME \
  --node tcp://127.0.0.1:26657 --gas 1000000 --gas-prices 10000000000aqdm -y
```

## Check

```bash
curl -s 127.0.0.1:26657/status | jq -r '.result.validator_info.voting_power'     # above 0 = active
```

Still 0 after a minute? `ownershipd-pq q tx <txhash> --node tcp://127.0.0.1:26657` shows why.

## Back up the validator key

`$QHOME/config/priv_validator_key.json` signs your blocks. Keep one copy **offline and encrypted** (for example a USB stick), never in cloud storage, never sent to anyone. Remove any temporary copies afterwards.
