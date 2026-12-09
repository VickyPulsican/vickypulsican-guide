# 4. Sync and run

Syncing GenesisL1 from block 1 takes days and starts on the older `genesis-ethermint` binary, so use a **snapshot**.

## Snapshot (fastest)

> Make sure `genesisd` is **not** running before you replace the data folder.

Stream the community snapshot straight into your home folder (no double disk usage):

```bash
sudo systemctl stop genesisd 2>/dev/null
rm -rf ~/.genesis/data
wget -qO- https://ftp.basementnodes.ca/snapshots/gl1/data.tar.lz4 | pv | lz4 -d | tar -xf - -C $HOME/.genesis
```

If that server is down, look for a current snapshot on [lcserve.zip](https://lcserve.zip) and replace the URL.

> **Never overwrite `~/.genesis/data/priv_validator_state.json` on a running validator** with one from a snapshot taken by someone else's node. On a fresh node it does not matter.

## State sync (alternative)

If the network has state-sync providers online:

```bash
cd ~/genesis-crypto
sh setup/state-sync.sh <moniker>
```

## systemd service

```bash
sudo tee /etc/systemd/system/genesisd.service > /dev/null <<EOF
[Unit]
Description=genesisd
After=network-online.target

[Service]
User=$USER
ExecStart=$(which genesisd) start --home $HOME/.genesis
Restart=on-failure
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now genesisd
journalctl -fu genesisd -o cat
```

## Is it synced?

```bash
genesisd status 2>&1 | jq -r '.sync_info | "height \(.latest_block_height)  catching_up=\(.catching_up)"'
```

Wait for `catching_up=false` before step 5. Compare the height with [ping.pub](https://ping.pub/genesisL1).

> If you shifted ports, `genesisd status` reads the RPC port from `client.toml`. To query a specific port: `curl -s localhost:<rpc-port>/status | jq .result.sync_info`

Next: [5. Create the validator](05-validator.md)
