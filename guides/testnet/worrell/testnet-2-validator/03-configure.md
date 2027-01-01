# 3. Configure

```bash
MONIKER="YourMoniker"
worrelld init "$MONIKER" --chain-id worrell-testnet-2 --default-denom uworrell
worrelld config set client chain-id worrell-testnet-2
worrelld config set client keyring-backend file
```

## Genesis, peers, gas

```bash
curl -s https://raw.githubusercontent.com/worrellchain/networks/main/worrell-testnet-2/genesis.json \
  -o $HOME/.worrell/config/genesis.json
sha256sum $HOME/.worrell/config/genesis.json
# must be: ed4555669ba42158ee97a59d9f4b527f8491833848a3e2440d38d127f89a018a

PEERS=$(curl -s https://raw.githubusercontent.com/worrellchain/networks/main/worrell-testnet-2/peers.txt | paste -sd, -)
sed -i "s|^persistent_peers *=.*|persistent_peers = \"$PEERS\"|" $HOME/.worrell/config/config.toml

sed -i 's|^minimum-gas-prices *=.*|minimum-gas-prices = "0.025uworrell"|' $HOME/.worrell/config/app.toml
```

Use the peer list as published: a malformed entry in `persistent_peers` stops the node at start.

## Optional: pruning, indexer

```bash
sed -i -e 's|^pruning *=.*|pruning = "custom"|' \
       -e 's|^pruning-keep-recent *=.*|pruning-keep-recent = "100"|' \
       -e 's|^pruning-interval *=.*|pruning-interval = "10"|' $HOME/.worrell/config/app.toml
sed -i -e 's|^indexer *=.*|indexer = "null"|' $HOME/.worrell/config/config.toml
```

With `indexer = "null"`, `worrelld q tx <hash>` answers "transaction indexing is disabled": that is expected.

## Other ports (only if 26656 / 26657 are taken)

Example with prefix `28`:

```bash
P=28
sed -i -e "s|tcp://0.0.0.0:26656|tcp://0.0.0.0:${P}656|" -e "s|tcp://127.0.0.1:26657|tcp://127.0.0.1:${P}657|" \
       -e "s|tcp://127.0.0.1:26658|tcp://127.0.0.1:${P}658|" \
       -e "s|localhost:6060|localhost:${P}060|" -e "s|:26660|:${P}660|" $HOME/.worrell/config/config.toml
sed -i -e "s|localhost:9090|localhost:${P}90|" -e "s|tcp://localhost:1317|tcp://localhost:${P}17|" $HOME/.worrell/config/app.toml
worrelld config set client node tcp://127.0.0.1:${P}657
sudo ufw allow ${P}656/tcp
```

The `worrelld` CLI does not read the RPC port from `config.toml`: without `client.toml` `node = ...` (set above) every query goes to 26657.

## Service

```bash
sudo tee /etc/systemd/system/worrelld.service > /dev/null << SERVICE
[Unit]
Description=Worrell testnet-2 node
After=network-online.target

[Service]
User=$USER
ExecStart=$(which worrelld) start --home $HOME/.worrell
Restart=on-failure
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
SERVICE

sudo systemctl daemon-reload
sudo systemctl enable worrelld
```

Back up `$HOME/.worrell/config/priv_validator_key.json` offline now. It cannot be recreated from a seed phrase.

> **Moving to another server:** stop and disable the old node first, then copy `priv_validator_key.json` **and** `$HOME/.worrell/data/priv_validator_state.json` (the last block you signed) from the stopped node to the new one, then start it. Take the state file fresh from the stopped node, never from an older backup, and never reset it. Never run one key on two servers.
