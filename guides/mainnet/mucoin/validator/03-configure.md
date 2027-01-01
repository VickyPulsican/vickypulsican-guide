# 3. Configure

## Init and genesis

```bash
MONIKER="YourMoniker"
$HOME/mucoin-bin/mucoind-v0.10.0 init "$MONIKER" --chain-id mucoin-1 --home $HOME/.mucoin

curl -L -o $HOME/.mucoin/config/genesis.json \
  https://raw.githubusercontent.com/dasgrid/mucoin/main/networks/mucoin-1/genesis.json
sha256sum $HOME/.mucoin/config/genesis.json
# must be: 87ebb6ceefd4d9a96c23bcefd0481e2c00efb2e2f155ce509944d9d38d9e2e55
```

## Cosmovisor folders

```bash
C=$HOME/.mucoin/cosmovisor
mkdir -p $C/genesis/bin $C/upgrades/v0.54.4/bin $C/upgrades/v0.55.0/bin $C/upgrades/server-token-swap-v1/bin
cp $HOME/mucoin-bin/mucoind-rewards-v0.7.0 $C/genesis/bin/mucoind
cp $HOME/mucoin-bin/mucoind-rewards-v0.8.0 $C/upgrades/v0.54.4/bin/mucoind
cp $HOME/mucoin-bin/mucoind-rewards-v0.9.0 $C/upgrades/v0.55.0/bin/mucoind
cp $HOME/mucoin-bin/mucoind-v0.10.0        $C/upgrades/server-token-swap-v1/bin/mucoind
ln -sfn $C/genesis $C/current
ln -sfn $C/current/bin/mucoind $HOME/go/bin/mucoind     # `mucoind` always = the active version
```

## Client, peers, gas, pruning

```bash
mucoind config set client chain-id mucoin-1
mucoind config set client keyring-backend file

PEERS="32361fe4a8e26a1096261c031a951ed31bb07598@169.58.22.139:26656,14b942af909ff8740c52bea456949a5de4be98e8@peer-mucoin.vinjan-inc.com:15756"
sed -i -e "s|^persistent_peers *=.*|persistent_peers = \"$PEERS\"|" $HOME/.mucoin/config/config.toml

sed -i -e 's|^minimum-gas-prices *=.*|minimum-gas-prices = "0.0025umuc"|' \
       -e 's|^pruning *=.*|pruning = "custom"|' \
       -e 's|^pruning-keep-recent *=.*|pruning-keep-recent = "100"|' \
       -e 's|^pruning-interval *=.*|pruning-interval = "10"|' $HOME/.mucoin/config/app.toml

# optional: no tx indexer on a validator
sed -i -e 's|^indexer *=.*|indexer = "null"|' $HOME/.mucoin/config/config.toml
```

The first peer is the official one (from `networks/mucoin-1`), the second a community peer.

## Other ports (only if 26656 / 26657 are taken)

Example with prefix `56`:

```bash
P=56
sed -i -e "s|tcp://0.0.0.0:26656|tcp://0.0.0.0:${P}656|" -e "s|tcp://127.0.0.1:26657|tcp://127.0.0.1:${P}657|" \
       -e "s|localhost:6060|localhost:${P}060|" -e "s|:26660|:${P}660|" $HOME/.mucoin/config/config.toml
sed -i -e "s|localhost:9090|localhost:${P}090|" -e "s|tcp://localhost:1317|tcp://localhost:${P}317|" $HOME/.mucoin/config/app.toml
mucoind config set client node tcp://localhost:${P}657
sudo ufw allow ${P}656/tcp
```

## Service (Cosmovisor)

```bash
sudo tee /etc/systemd/system/mucoind.service > /dev/null << SERVICE
[Unit]
Description=MuCoin node (cosmovisor)
After=network-online.target

[Service]
User=$USER
ExecStart=$(which cosmovisor) run start --home $HOME/.mucoin
Environment="DAEMON_NAME=mucoind"
Environment="DAEMON_HOME=$HOME/.mucoin"
Environment="DAEMON_RESTART_AFTER_UPGRADE=true"
Environment="DAEMON_ALLOW_DOWNLOAD_BINARIES=false"
Environment="UNSAFE_SKIP_BACKUP=true"
Restart=on-failure
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
SERVICE

sudo systemctl daemon-reload
sudo systemctl enable mucoind
```

Back up `$HOME/.mucoin/config/priv_validator_key.json` offline now. It cannot be recreated from a seed phrase.

> **Moving to another server:** stop and disable the old node first, then copy `priv_validator_key.json` **and** `$HOME/.mucoin/data/priv_validator_state.json` (the last block you signed) from the stopped node to the new one, then start it. Take the state file fresh from the stopped node, never from an older backup, and never reset it. Never run one key on two servers.
