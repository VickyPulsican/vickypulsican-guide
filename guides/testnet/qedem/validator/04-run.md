# 4. Run the node

As **root**:

```bash
cat > /etc/systemd/system/qedemd.service <<'UNIT'
[Unit]
Description=Qedem testnet node
After=network-online.target
Wants=network-online.target

[Service]
User=qedem
WorkingDirectory=/home/qedem
ExecStart=/usr/local/bin/ownershipd-pq start --home /home/qedem/.qedem --chain-id qedem-testnet-1 --minimum-gas-prices=0aqdm --evm.min-tip=0
Restart=on-failure
RestartSec=5
LimitNOFILE=65535
Nice=5
MemoryMax=8G

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload && systemctl enable --now qedemd
journalctl -u qedemd -f        # Ctrl+C to leave
```

`Nice` and `MemoryMax` keep the node polite on a server that runs other nodes too. Drop them on a dedicated server.

## Wait for sync

```bash
curl -s 127.0.0.1:26657/status | jq '.result.sync_info | {latest_block_height, catching_up}'
```

Continue only when `catching_up` is `false` **and** the height matches the [explorer](https://explorer.qedem.net). State sync takes a few minutes.
