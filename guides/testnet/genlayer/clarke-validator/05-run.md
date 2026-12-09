# 5. Run

## 1. Docker log rotation (once per server)

```bash
cat /etc/docker/daemon.json 2>/dev/null || cat > /etc/docker/daemon.json <<'EOF'
{ "log-driver": "json-file", "log-opts": { "max-size": "50m", "max-file": "3" } }
EOF
systemctl restart docker
```

## 2. WebDriver — localhost only ⚠️

Docker-published ports **bypass UFW**. The release compose file publishes `4444` on all interfaces — bind it to localhost first:

```bash
cd /opt/genlayer/v0.6.1
cp docker-compose.yaml docker-compose.yaml.orig
sed -i 's|- "${WEBDRIVER_PORT:-4444}:4444"|- "127.0.0.1:${WEBDRIVER_PORT:-4444}:4444"|' docker-compose.yaml
grep -n 4444 docker-compose.yaml
```

Start only the WebDriver (the node runs from systemd, not Docker):

```bash
docker compose up -d webdriver-container
docker ps --format '{{.Names}}  {{.Status}}  {{.Ports}}'
```

Expected: `genlayer-node-webdriver  Up ... (healthy)  127.0.0.1:4444->4444/tcp`

Optional (shared server) — cap its resources:

```bash
docker update --memory 2g --memory-swap 2g --cpus 1 genlayer-node-webdriver
```

## 3. Doctor

```bash
set -a; . /etc/genlayer.env; set +a
./bin/genlayernode doctor -c $(pwd)/configs/node/config.yaml
```

Expected: chain RPC/WebSocket ✓, consensus deployment ✓, wallets ✓, operator key unlocked ✓, GenVM ✓, WebDriver ✓.
Normal before start: `node not reachable at .../health — start the node to check`.

If doctor reports an incomplete precompile cache:

```bash
./bin/genlayernode doctor fix
```

## 4. systemd service

```bash
cat > /etc/systemd/system/genlayer.service <<'EOF'
[Unit]
Description=GenLayer Clarke validator
After=network-online.target docker.service
Wants=network-online.target

[Service]
User=root
WorkingDirectory=/opt/genlayer/v0.6.1
EnvironmentFile=/etc/genlayer.env
ExecStart=/opt/genlayer/v0.6.1/bin/genlayernode run -c /opt/genlayer/v0.6.1/configs/node/config.yaml
Restart=on-failure
RestartSec=30
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now genlayer
```

### Optional: shared server limits

Add under `[Service]` so GenLayer can never starve other nodes:

```ini
MemoryMax=10G        # >= 10G so 8 GenVM permits are available
CPUQuota=200%
OOMScoreAdjust=1000  # if RAM runs out, the kernel kills GenLayer first
Nice=10
```

## 5. Verify

```bash
systemctl status genlayer --no-pager | head -6
curl -s localhost:9153/health | python3 -m json.tool | head -40
journalctl -u genlayer -f
```

Look for `Node is synced!!!` and `Primed for epoch`. In the Telegram group with Deckard, send `/status`.

> Until your self-stake reaches 42,000 GEN, health shows `consensus.stake: warning` and the node gets no duties.

Next: [LLM providers →](06-llm.md)
