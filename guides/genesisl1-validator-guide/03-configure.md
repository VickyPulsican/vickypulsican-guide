# 3. Configure

Replace `<moniker>` with your node name. The home folder is `~/.genesis`.

## Option A: official helper script (recommended)

The repo ships a script that sets the chain-id, initialises the node, installs the default configs and fetches the genesis file and peers:

```bash
cd ~/genesis-crypto
sh setup/quick-sync.sh <moniker>
```

It asks for confirmation and also runs `make install`, so it is safe to use after step 2.

## Option B: by hand

```bash
genesisd config chain-id genesis_29-2
genesisd init <moniker> --chain-id genesis_29-2

cd ~/genesis-crypto
cp configs/default_app.toml    ~/.genesis/config/app.toml
cp configs/default_config.toml ~/.genesis/config/config.toml
sed -i 's/^moniker = .*/moniker = "<moniker>"/' ~/.genesis/config/config.toml

sh utils/fetch/state.sh    # genesis.json
sh utils/fetch/peers.sh    # seeds and persistent peers
```

## Validator settings

Recommended values for a validator. They keep the disk small and the node fast.

**`~/.genesis/config/app.toml`**

```toml
minimum-gas-prices = "50000000000el1"   # network default

pruning = "custom"
pruning-keep-recent = "1000"
pruning-interval = "10"

[api]
enable = false          # no public API on a validator

[json-rpc]
address = "127.0.0.1:8545"   # keep EVM RPC private on a validator
```

**`~/.genesis/config/config.toml`**

```toml
indexer = "null"                 # a validator does not need tx indexing
double_sign_check_height = 10    # refuse to start if this key signed in the last 10 blocks
```

```bash
cd ~/.genesis/config
sed -i 's/^pruning = .*/pruning = "custom"/; s/^pruning-keep-recent = .*/pruning-keep-recent = "1000"/; s/^pruning-interval = .*/pruning-interval = "10"/' app.toml
sed -i 's/^indexer = .*/indexer = "null"/; s/^double_sign_check_height = .*/double_sign_check_height = 10/' config.toml
```

> `double_sign_check_height` is a cheap safety net: if you ever start a second copy of the validator by mistake, the node refuses to sign instead of getting you **slashed and tombstoned**.

## Custom ports (more than one node on the server)

The repo has a port shifter that moves every port in `client.toml`, `config.toml` and `app.toml` by a fixed amount:

```bash
cd ~/genesis-crypto
sh utils/tools/port-shifter.sh <increment>   # e.g. 1000: 26656 -> 27656, 26657 -> 27657, ...
```

Only needed if the default ports are already in use. Check what is taken before you pick a number:

```bash
ss -ltnp | awk '{print $4}' | grep -oE '[0-9]+$' | sort -n | uniq
```

After shifting, the CLI talks to the new RPC port automatically (it is written to `client.toml`).

Next: [4. Sync and run](04-sync.md)
