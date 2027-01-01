# 3. Configure

```bash
MONIKER="YourMoniker"
atlasd init "$MONIKER" --chain-id itineraria-1
atlasd config set client chain-id itineraria-1
atlasd config set client keyring-backend file
```

## Genesis

```bash
curl -L -o $HOME/.atlas/config/genesis.json \
  https://raw.githubusercontent.com/atlas-depin/networks/main/testnet/genesis/genesis.json
sha256sum $HOME/.atlas/config/genesis.json
# must be: dab3f837420bb77318ff0af382171a32a192c79bc68e5aa8121a1fd29402a297
```

## Peers, seed, pruning

Peers and seed from the official [networks repo](https://github.com/atlas-depin/networks/tree/main/testnet/genesis):

```bash
PEERS="0b74c3e67f36bd1a808a5da2cb21f0e831270171@188.68.36.11:28656,c1f90424ad4224b9fd8fd756f602bc5489209db5@65.109.32.61:14356,565f78d4137b3af129cab42e582563ccc83d225f@195.3.222.20:28656,cb05c18878c91a269dcd656f674fca23ece36837@116.202.218.189:32656,5fdf5cebdca8f41238b9a81a5cc19a1cca0ca566@146.19.24.32:56656,e701138b2a23db46f8fd9518a6cd7669b2f8c679@69.129.192.135:46656,412f338fe2e8e1de27dc33e99a515f4292f837b5@42.119.242.229:26651,9551a410d0038c0f32dadb1d90d76b11d453d75f@65.108.229.19:27016,91afae91a317103d11ba9f876e173a7574ce5fcf@155.94.170.5:26656,875b69641b227f33c8e22cf0396753da46da8ea3@192.3.154.237:26656"
SEEDS="df0ea9723b282ca81cff7081e83bce6b5c2744e0@atlas-testnet-seed.kynraze.com:46660"
sed -i -e "s|^persistent_peers *=.*|persistent_peers = \"$PEERS\"|" \
       -e "s|^seeds *=.*|seeds = \"$SEEDS\"|" $HOME/.atlas/config/config.toml

# optional: smaller disk, no tx indexer
sed -i -e 's|^pruning *=.*|pruning = "custom"|' \
       -e 's|^pruning-keep-recent *=.*|pruning-keep-recent = "100"|' \
       -e 's|^pruning-interval *=.*|pruning-interval = "10"|' $HOME/.atlas/config/app.toml
sed -i -e 's|^indexer *=.*|indexer = "null"|' $HOME/.atlas/config/config.toml
```

The newest peer list is always in [`peers.txt`](https://github.com/atlas-depin/networks/blob/main/testnet/genesis/peers.txt): `curl -s https://raw.githubusercontent.com/atlas-depin/networks/main/testnet/genesis/peers.txt | paste -sd, -`

## Other ports (only if 26656 / 26657 are taken)

Example with prefix `37`:

```bash
P=37
sed -i -e "s|tcp://0.0.0.0:26656|tcp://0.0.0.0:${P}656|" -e "s|tcp://127.0.0.1:26657|tcp://127.0.0.1:${P}657|" \
       -e "s|localhost:6060|localhost:${P}060|" -e "s|:26660|:${P}660|" $HOME/.atlas/config/config.toml
sed -i -e "s|localhost:9090|localhost:${P}090|" -e "s|tcp://localhost:1317|tcp://localhost:${P}317|" $HOME/.atlas/config/app.toml
atlasd config set client node tcp://localhost:${P}657
sudo ufw allow ${P}656/tcp
```

## Service

```bash
sudo tee /etc/systemd/system/atlasd.service > /dev/null << SERVICE
[Unit]
Description=Atlas DePIN node
After=network-online.target

[Service]
User=$USER
ExecStart=$(which atlasd) start --home $HOME/.atlas
Restart=on-failure
RestartSec=5
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
SERVICE

sudo systemctl daemon-reload
sudo systemctl enable atlasd
```

Back up `$HOME/.atlas/config/priv_validator_key.json` offline now. It cannot be recreated from a seed phrase.

> **Moving to another server:** stop and disable the old node first, then copy `priv_validator_key.json` **and** `$HOME/.atlas/data/priv_validator_state.json` (the last block you signed) from the stopped node to the new one, then start it. Take the state file fresh from the stopped node, never from an older backup, and never reset it. Never run one key on two servers.
