# 4. State sync and run

State sync downloads a recent snapshot of the chain state from an RPC node instead of replaying every block. Your node is ready in minutes.

## systemd service

```bash
sudo tee /etc/systemd/system/luxad.service > /dev/null <<EOF
[Unit]
Description=LUXA node (luxa-1)
After=network-online.target

[Service]
User=$USER
ExecStart=$(which luxad) start --home $HOME/.luxa
Restart=on-failure
RestartSec=5
LimitNOFILE=65535
# optional: cap CPU if the server runs other nodes
# CPUQuota=200%

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable luxad
```

## State sync

Uses our public RPC as the trusted source. Any synced LUXA RPC with state-sync snapshots works.

```bash
sudo systemctl stop luxad
cp ~/.luxa/data/priv_validator_state.json ~/.luxa/priv_validator_state.json.backup
luxad comet unsafe-reset-all --home ~/.luxa --keep-addr-book

SNAP_RPC="https://luxa-rpc.vickypulsican.com:443"
LATEST=$(curl -s $SNAP_RPC/block | jq -r .result.block.header.height)
TRUST_HEIGHT=$((LATEST - 1000))
TRUST_HASH=$(curl -s "$SNAP_RPC/block?height=$TRUST_HEIGHT" | jq -r .result.block_id.hash)
echo "latest $LATEST  trust $TRUST_HEIGHT  $TRUST_HASH"

sed -i -E "s|^(enable[[:space:]]+=[[:space:]]+).*$|\1true| ; \
s|^(rpc_servers[[:space:]]+=[[:space:]]+).*$|\1\"$SNAP_RPC,$SNAP_RPC\"| ; \
s|^(trust_height[[:space:]]+=[[:space:]]+).*$|\1$TRUST_HEIGHT| ; \
s|^(trust_hash[[:space:]]+=[[:space:]]+).*$|\1\"$TRUST_HASH\"|" ~/.luxa/config/config.toml

mv ~/.luxa/priv_validator_state.json.backup ~/.luxa/data/priv_validator_state.json
sudo systemctl start luxad
journalctl -fu luxad -o cat
```

You should see `Discovered new snapshot` and then `Applied snapshot chunk`. A few minutes later blocks start to come in.

> If no snapshot is found, the RPC you chose has no state-sync snapshots. Ask in the LUXA Discord for a current snapshot or another state-sync RPC.

After the node is synced, turn state sync off so a restart does not try again:

```bash
sed -i -E "s|^(enable[[:space:]]+=[[:space:]]+)true|\1false|" ~/.luxa/config/config.toml
```

> The `enable =` line above is the one in the `[statesync]` section. Check with `grep -n -A2 '^\[statesync\]' ~/.luxa/config/config.toml`.

## Is it synced?

```bash
luxad status 2>&1 | jq -r '.sync_info | "height \(.latest_block_height)  catching_up=\(.catching_up)"'
```

Wait for `catching_up=false`. Compare with the [explorer](https://explorer.luxaecosystem.xyz/luxa).

Next: [5. Creating a validator](05-validator.md)
