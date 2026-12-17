# 3. Configure

```bash
MONIKER="YourMoniker"
nexaraild init "$MONIKER" --chain-id nexarail-mainnet-2
nexaraild config chain-id nexarail-mainnet-2
nexaraild config keyring-backend file
```

## Genesis

```bash
curl -L -o $HOME/.nexarail/config/genesis.json \
  https://github.com/Bookings-cpu/nexarail/releases/download/mainnet-genesis-nexarail-mainnet-2/genesis.json
sha256sum $HOME/.nexarail/config/genesis.json
# must be: d2d6933fbdf2fed1727c9906dfb41024871c3c20636a6b366ae8414d5af54d62
```

## Peers, gas, pruning

Official persistent peers (use all five):

```bash
PEERS="1af9139d59677cc42ff2924c89f9cf9e0c980246@5.161.85.160:26656,d91372d5918d870c7861a2eb3e99b90d7c5882ca@5.161.103.203:26656,8776e496483fefbbc4dc17749f5ec80ab121fe2c@5.161.99.76:26656,45668d1ae375f39fce47dfa96e76db7946da7188@5.161.94.47:26656,bbd2b07264da053541128a0677540bc95bf415c6@5.161.72.48:26656"
sed -i -e "s|^persistent_peers *=.*|persistent_peers = \"$PEERS\"|" $HOME/.nexarail/config/config.toml

# official minimum gas price
sed -i -e 's|^minimum-gas-prices *=.*|minimum-gas-prices = "0.001unxrl"|' $HOME/.nexarail/config/app.toml

# optional: smaller disk (keep the last 100 states)
sed -i -e 's|^pruning *=.*|pruning = "custom"|' \
       -e 's|^pruning-keep-recent *=.*|pruning-keep-recent = "100"|' \
       -e 's|^pruning-interval *=.*|pruning-interval = "10"|' $HOME/.nexarail/config/app.toml

# optional: a validator does not need the tx indexer
sed -i -e 's|^indexer *=.*|indexer = "null"|' $HOME/.nexarail/config/config.toml
```

## Other ports (only if 26656 / 26657 are taken)

Example with prefix `46`:

```bash
sed -i -e 's|tcp://0.0.0.0:26656|tcp://0.0.0.0:46656|' -e 's|tcp://127.0.0.1:26657|tcp://127.0.0.1:46657|' \
       -e 's|localhost:6060|localhost:46060|' $HOME/.nexarail/config/config.toml
sed -i -e 's|localhost:9090|localhost:9290|' -e 's|localhost:9091|localhost:9291|' $HOME/.nexarail/config/app.toml
nexaraild config node tcp://127.0.0.1:46657
```

Open the new P2P port in ufw and use the new RPC port in the commands of the next steps.

## Service

```bash
sudo tee /etc/systemd/system/nexaraild.service > /dev/null << SERVICE
[Unit]
Description=NexaRail node
After=network-online.target
Wants=network-online.target

[Service]
User=$USER
ExecStart=$HOME/go/bin/nexaraild start --home $HOME/.nexarail
Restart=on-failure
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
SERVICE

sudo systemctl daemon-reload
sudo systemctl enable nexaraild
```

Back up `$HOME/.nexarail/config/priv_validator_key.json` offline now. It cannot be recreated from a seed phrase.
