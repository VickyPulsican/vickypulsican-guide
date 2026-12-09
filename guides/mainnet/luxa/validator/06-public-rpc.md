# 6. Public RPC node

A public RPC node serves wallets, explorers and other validators (state sync). Run it on a **separate server** from the validator. Install it like steps 2 to 4, skip step 5, and use these settings.

## Node settings

**`~/.luxa/config/app.toml`**

```toml
pruning = "custom"
pruning-keep-recent = "100"
pruning-interval = "10"

snapshot-interval = 1000        # lets other nodes state-sync from you
snapshot-keep-recent = 2

[api]
enable = true
address = "tcp://127.0.0.1:1317"

[grpc]
address = "127.0.0.1:9090"
```

**`~/.luxa/config/config.toml`**

```toml
[rpc]
laddr = "tcp://127.0.0.1:26657"
max_open_connections = 300

[tx_index]
indexer = "kv"
```

**Optional:** cap the node so traffic spikes cannot take the whole server: add `CPUQuota=200%` and `Nice=5` under `[Service]` in `/etc/systemd/system/luxad.service`.

Restart: `sudo systemctl daemon-reload && sudo systemctl restart luxad`

## HTTPS with Apache

Point `rpc.example.com` and `api.example.com` at the server, then:

```bash
sudo apt install -y apache2 certbot python3-certbot-apache
sudo a2enmod proxy proxy_http proxy_wstunnel rewrite headers ssl
sudo tee /etc/apache2/sites-available/luxa-rpc.conf > /dev/null <<'EOF'
<VirtualHost *:80>
    ServerName rpc.example.com
    ProxyPreserveHost On
    RewriteEngine On
    RewriteCond %{HTTP:Upgrade} =websocket [NC]
    RewriteRule ^/websocket$ ws://127.0.0.1:26657/websocket [P,L]
    ProxyPass        / http://127.0.0.1:26657/
    ProxyPassReverse / http://127.0.0.1:26657/
    Header always set Access-Control-Allow-Origin "*"
</VirtualHost>
<VirtualHost *:80>
    ServerName api.example.com
    ProxyPass        / http://127.0.0.1:1317/
    ProxyPassReverse / http://127.0.0.1:1317/
    Header always set Access-Control-Allow-Origin "*"
</VirtualHost>
EOF
sudo a2ensite luxa-rpc.conf && sudo apache2ctl configtest && sudo systemctl reload apache2
sudo certbot --apache --redirect -d rpc.example.com -d api.example.com
```

Test:

```bash
curl -s https://rpc.example.com/status | jq -r .result.sync_info.latest_block_height
curl -s https://api.example.com/cosmos/base/tendermint/v1beta1/blocks/latest | jq -r .block.header.height
```

## Rate limit

Block clients that flood the node (30 s ban):

```bash
sudo DEBIAN_FRONTEND=noninteractive apt install -y --no-install-recommends libapache2-mod-evasive
sudo systemctl disable --now postfix 2>/dev/null; sudo systemctl mask postfix
sudo mkdir -p /var/log/mod_evasive && sudo chown www-data: /var/log/mod_evasive
sudo tee /etc/apache2/mods-available/evasive.conf > /dev/null <<'EOF'
<IfModule mod_evasive20.c>
    DOSHashTableSize   3097
    DOSPageCount       60
    DOSSiteCount       300
    DOSPageInterval    1
    DOSSiteInterval    1
    DOSBlockingPeriod  30
    DOSLogDir          "/var/log/mod_evasive"
    DOSWhitelist       127.0.0.1
</IfModule>
EOF
sudo a2enmod evasive && sudo systemctl reload apache2
```

## Share it

Add your RPC, REST and peer to [`luxa/chain.json`](https://github.com/cosmos/chain-registry/blob/master/luxa/chain.json) in the Cosmos chain-registry with a pull request, so wallets and explorers can use them.

Next: [7. Monitoring](07-monitoring.md)
