# 3. Create and configure the node

Work as the `qedem` user:

```bash
su - qedem
export MONIKER="your-validator-name"     # public, no quotes inside
export QHOME=$HOME/.qedem
```

## Create

```bash
ownershipd-pq init "$MONIKER" --chain-id qedem-testnet-1 --consensus-key-algo ml_dsa_65 --home $QHOME
```

`--consensus-key-algo ml_dsa_65` is **required**: the chain accepts only ML-DSA-65 validator keys, so a node created without it can never become a validator.

## Genesis

```bash
curl -sf https://rpc.qedem.net/comet/genesis \
  | python3 -c "import json,sys; json.dump(json.load(sys.stdin)['result']['genesis'], open(sys.argv[1], 'w'))" \
    $QHOME/config/genesis.json
ownershipd-pq genesis validate-genesis --home $QHOME
grep -o '"chain_id": *"[^"]*"' $QHOME/config/genesis.json      # qedem-testnet-1
```

Use `python3` as shown, not `jq`: old `jq` rounds very large numbers.

## Peers, mempool, block time

Take the current peer from the official guide (step 4).

```bash
PEERS="6a862f3539f55950f69bcc6b2eae01215d9887a3@rpc.qedem.net:26656"
sed -i -e "s|^persistent_peers = .*|persistent_peers = \"$PEERS\"|" \
       -e 's|^type = "flood"|type = "app"|' \
       -e 's|^timeout_commit = .*|timeout_commit = "4s"|' $QHOME/config/config.toml
```

| Setting | Why |
|---|---|
| `type = "app"` | Qedem's EVM mempool needs CometBFT's app mempool |
| `timeout_commit = "4s"` | matches the network's ~5 s blocks |

**`external_address`** tells other nodes your IP. The official guide sets it to `<your IP>:26656` so peers can dial you. You may also leave it empty: your node still connects out to its peers and signs normally.

## State sync

Every node keeps only the last ~100,000 blocks (about 5.6 days), so a new node starts from a recent snapshot:

```bash
TRUST=$(curl -sf https://rpc.qedem.net/comet/block | python3 -c "import json,sys; print(int(json.load(sys.stdin)['result']['block']['header']['height']) - 2000)")
TRUST_HASH=$(curl -sf "https://rpc.qedem.net/comet/block?height=$TRUST" | python3 -c "import json,sys; print(json.load(sys.stdin)['result']['block_id']['hash'])")
sed -i -e '/^\[statesync\]/,/^\[/ s|^enable = .*|enable = true|' \
       -e "s|^rpc_servers = .*|rpc_servers = \"https://rpc.qedem.net:443/comet/,https://rpc.qedem.net:443/comet/\"|" \
       -e "s|^trust_height = .*|trust_height = $TRUST|" \
       -e "s|^trust_hash = .*|trust_hash = \"$TRUST_HASH\"|" $QHOME/config/config.toml
```

## App settings

```bash
sed -i -e 's|^minimum-gas-prices = .*|minimum-gas-prices = "0aqdm"|' \
       -e 's|^pruning = .*|pruning = "custom"|' \
       -e 's|^pruning-keep-recent = .*|pruning-keep-recent = "100"|' \
       -e 's|^pruning-interval = .*|pruning-interval = "10"|' \
       -e 's|^min-retain-blocks = .*|min-retain-blocks = 51840|' \
       -e 's|^iavl-cache-size = .*|iavl-cache-size = 100000|' \
       -e 's|^evm-chain-id = .*|evm-chain-id = 16180339|' $QHOME/config/app.toml
```

| Setting | Why |
|---|---|
| `evm-chain-id = 16180339` | the default (262144) is wrong for Qedem |
| `minimum-gas-prices = "0aqdm"` | the chain itself enforces the 10 gwei floor |
| pruning, `min-retain-blocks` | keeps the disk small |
| `iavl-cache-size = 100000` | the default cache grows the node to ~1.5 GB of memory |

## Optional: own port range (server with other nodes)

If step 1 showed the standard ports in use, move Qedem to a free range, for example 47xxx. Check that it is free first: `ss -ltn | grep ':47' || echo free`.

```bash
P=47
sed -i -e "s|^laddr = \"tcp://0.0.0.0:26656\"|laddr = \"tcp://0.0.0.0:${P}656\"|" \
       -e "s|^laddr = \"tcp://127.0.0.1:26657\"|laddr = \"tcp://127.0.0.1:${P}657\"|" \
       -e "s|^proxy_app = .*|proxy_app = \"tcp://127.0.0.1:${P}658\"|" \
       -e "s|^pprof_laddr = .*|pprof_laddr = \"localhost:${P}060\"|" $QHOME/config/config.toml
sed -i -e "s|localhost:1317|localhost:${P}317|; s|0.0.0.0:1317|127.0.0.1:${P}317|" \
       -e "s|localhost:9090|localhost:${P}090|; s|0.0.0.0:9090|127.0.0.1:${P}090|" \
       -e "s|127.0.0.1:8545|127.0.0.1:${P}545|; s|0.0.0.0:8545|127.0.0.1:${P}545|" \
       -e "s|127.0.0.1:8546|127.0.0.1:${P}546|; s|0.0.0.0:8546|127.0.0.1:${P}546|" $QHOME/config/app.toml
sed -i "s|^node = .*|node = \"tcp://127.0.0.1:${P}657\"|" $QHOME/config/client.toml
grep -E '^(laddr|proxy_app|pprof_laddr)' $QHOME/config/config.toml
```

Then open `${P}656/tcp` in ufw instead of 26656, and use `127.0.0.1:${P}657` wherever this guide says `26657`.
