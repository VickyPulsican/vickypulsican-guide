# 4. Run the node

Pick a node number nobody else uses (the genesis validators are 0 to 3, so joiners use 4, 5, 6 ... ask on Discord which numbers are taken) and take the **seed list** (`0@IP:9400,1@IP:9400,...`) from the official page.

A systemd service keeps it running and restarts it after a crash or reboot:

```bash
cat > /etc/systemd/system/qubit-node.service <<'UNIT'
[Unit]
Description=Qubit testnet node
After=network-online.target
Wants=network-online.target

[Service]
User=root
ExecStart=/usr/local/bin/qubit-node --id <YOUR_NUMBER> --listen 0.0.0.0:9400 --rpc 0.0.0.0:10400 \
  --bootstrap-peers <SEEDS_FROM_OFFICIAL_PAGE> --join \
  --data-dir /var/lib/qubit/node/data --key-file /var/lib/qubit/node/validator.key --genesis /var/lib/qubit/node/genesis.txt
Restart=always
RestartSec=10
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload && systemctl enable --now qubit-node
journalctl -u qubit-node -f
```

`--join` means "not in the genesis file": the node follows the chain first and starts voting once the registry seats your key. The metrics page listens on the RPC port + 1000 (11400) on all interfaces, so make sure the firewall does **not** allow 11400.

Check it is following the chain (heights rising, 0 blocks behind):

```bash
curl -s localhost:11400/metrics | grep -E '^qubit_(finalized_height|blocks_behind|connected_peers|syncing) '
```
