# 4. Configure

All commands run in `/opt/genlayer/v0.6.1`.

## 1. config.yaml (Clarke values)

The release ships a sample `configs/node/config.yaml`. Back it up, then set only these fields:

```bash
cd /opt/genlayer/v0.6.1
C=configs/node/config.yaml
cp $C $C.orig
sed -i 's|genlayerchainrpcurl: "FILLME"|genlayerchainrpcurl: "https://rpc.testnet-chain.genlayer.com/"|' $C
sed -i 's|genlayerchainwebsocketurl: "FILLME"|genlayerchainwebsocketurl: "wss://rpc.testnet-chain.genlayer.com/"|' $C
sed -i 's|provider: "FILLME"|provider: "conduit"|' $C
sed -i 's|consensusaddress: ""|consensusaddress: "0xA79dA7c238905fD0F10298cD579B0733ad1B1d0E"|' $C
sed -i 's|chainid: ""|chainid: "4221"|' $C
sed -i 's|^  # genesis: <deploy-block>.*|  genesis: 713692|' $C
sed -i 's|^  # network: "custom"|  network: "clarke"|' $C
sed -i 's|validatorWalletAddress: ""|validatorWalletAddress: "<VALIDATOR_WALLET>"|' $C
sed -i 's|operatorAddress: ""|operatorAddress: "<OPERATOR_ADDRESS>"|' $C
diff $C.orig $C
```

`diff` should show exactly these lines changed.

### Optional: shared server

If other nodes run on the same machine, lower the GenVM budget (one LLM duty run costs 8 permits):

```bash
sed -i 's|^  permits: 32 |  permits: 8 |' $C
sed -i 's|^  sync_permits: 256 |  sync_permits: 64 |' $C
```

## 2. Secrets env file

Secrets never go in `config.yaml`.

```bash
install -m 600 /dev/null /etc/genlayer.env
nano /etc/genlayer.env
```

```ini
GENLAYERNODE_PASSWORD=<operator EXPORT password>
GENLAYERNODE_ROLLUP_GENLAYERCHAINRPCKEY=<Conduit API key>
```

- No spaces around `=`, no quotes.
- If the password has `$`, `` ` ``, `\`, `"`, `#`, `!` or spaces, wrap it in single quotes: `'...'`.
- LLM keys are added in [step 6](06-llm.md).

## 3. Import the operator key

Copy the file instead of passing passwords on the command line (keeps them out of shell history):

```bash
install -d -m 700 ./data/node/keystore
test ! -e ./data/node/keystore/operator.json && \
  install -m 600 /root/<OPERATOR>-keystore.json ./data/node/keystore/operator.json
ls -la ./data/node/keystore/
```

> Never run two nodes with the same operator key.

Next: [Run →](05-run.md)
