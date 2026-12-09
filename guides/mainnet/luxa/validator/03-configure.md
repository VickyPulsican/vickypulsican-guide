# 3. Configure

Replace `<moniker>` with your node name. The home folder is `~/.luxa`.

## Initialise

```bash
luxad init <moniker> --chain-id luxa-1
luxad config set client chain-id luxa-1
luxad config set client keyring-backend file
```

`keyring-backend file` keeps your wallet key encrypted with a password on disk.

## Genesis

```bash
curl -Ls https://luxaecosystem.xyz/genesis.json > ~/.luxa/config/genesis.json
sha256sum ~/.luxa/config/genesis.json
# 3da9b57fa81220b9af6bd78f83956116579305d6474ea08b7756d70167199fa4
```

The hash must match. If it does not, do not start the node.

## Peers

Take the current persistent peers from the [Cosmos chain-registry](https://github.com/cosmos/chain-registry/blob/master/luxa/chain.json):

```bash
PEERS=$(curl -s https://raw.githubusercontent.com/cosmos/chain-registry/master/luxa/chain.json \
  | jq -r '[.peers.persistent_peers[] | "\(.id)@\(.address)"] | join(",")')
echo "$PEERS"
sed -i -e "s|^persistent_peers *=.*|persistent_peers = \"$PEERS\"|" ~/.luxa/config/config.toml
```

## Validator settings

**`~/.luxa/config/app.toml`**

```toml
minimum-gas-prices = "0.001uluxa"

pruning = "custom"
pruning-keep-recent = "100"
pruning-interval = "10"

[api]
enable = false
```

**`~/.luxa/config/config.toml`**

```toml
indexer = "null"
double_sign_check_height = 10
```

```bash
cd ~/.luxa/config
sed -i 's/^minimum-gas-prices *=.*/minimum-gas-prices = "0.001uluxa"/' app.toml
sed -i 's/^pruning *=.*/pruning = "custom"/; s/^pruning-keep-recent *=.*/pruning-keep-recent = "100"/; s/^pruning-interval *=.*/pruning-interval = "10"/' app.toml
sed -i 's/^indexer *=.*/indexer = "null"/; s/^double_sign_check_height *=.*/double_sign_check_height = 10/' config.toml
```

> `double_sign_check_height = 10` makes the node refuse to sign if this key signed in the last 10 blocks, so an accidental second copy of your validator does not get you **tombstoned**.

## Custom ports (only if 26656 / 26657 are taken)

Example: move every port up by 1000 (26656 → 27656, 26657 → 27657, ...):

```bash
P=27
sed -i -e "s%:26658%:${P}658%; s%:26657%:${P}657%; s%:6060%:${P}060%; s%:26656%:${P}656%; s%:26660%:${P}660%" ~/.luxa/config/config.toml
sed -i -e "s%:1317%:${P}317%; s%:9090%:${P}090%; s%:9091%:${P}091%" ~/.luxa/config/app.toml
sed -i -e "s%:26657%:${P}657%" ~/.luxa/config/client.toml
```

Check what is already in use first: `ss -ltnp`

Next: [4. State sync and run](04-state-sync.md)
