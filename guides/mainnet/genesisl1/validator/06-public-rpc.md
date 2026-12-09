# 6. Public RPC node

A public RPC node serves wallets, explorers and dApps. Run it on a **separate server** from the validator (see [1. Requirements](01-requirements.md)). Install and sync it exactly like steps 2 to 4, but **skip step 5** and use these settings instead.

## Node settings

**`~/.genesis/config/app.toml`**

```toml
pruning = "default"

[api]
enable = true
address = "tcp://127.0.0.1:1317"

[grpc]
enable = true
address = "127.0.0.1:9090"

[json-rpc]
enable = true
address = "127.0.0.1:8545"
ws-address = "127.0.0.1:8546"
api = "eth,net,web3,txpool"
```

**`~/.genesis/config/config.toml`**

```toml
[rpc]
laddr = "tcp://127.0.0.1:26657"

[tx_index]
indexer = "kv"   # needed for tx search by explorers and wallets
```

> Bind every service to **127.0.0.1** and publish it only through the web server below. Anything on `0.0.0.0` skips your HTTPS, rate limit and CORS rules.

Restart: `sudo systemctl restart genesisd`

## HTTPS with Apache

DNS: point one A record per service at the server, e.g. `rpc`, `api`, `grpc`, `evm`, `wss` under your domain. Then:

```bash
sudo apt install -y apache2 certbot python3-certbot-apache
sudo a2enmod proxy proxy_http proxy_wstunnel proxy_http2 http2 rewrite headers ssl
```

Create `/etc/apache2/sites-available/gl1-rpc.conf` (replace `example.com`):

```apache
# CometBFT RPC (+ /websocket)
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

# REST API
<VirtualHost *:80>
    ServerName api.example.com
    ProxyPass        / http://127.0.0.1:1317/
    ProxyPassReverse / http://127.0.0.1:1317/
    Header always set Access-Control-Allow-Origin "*"
</VirtualHost>

# EVM JSON-RPC
<VirtualHost *:80>
    ServerName evm.example.com
    ProxyPass        / http://127.0.0.1:8545/ timeout=70
    ProxyPassReverse / http://127.0.0.1:8545/
    Header always set Access-Control-Allow-Origin "*"
    Header always set Access-Control-Allow-Headers "Content-Type"
</VirtualHost>

# EVM WebSocket
<VirtualHost *:80>
    ServerName wss.example.com
    RewriteEngine On
    RewriteRule ^/?(.*) ws://127.0.0.1:8546/$1 [P,L]
</VirtualHost>

# gRPC (HTTP/2)
<VirtualHost *:80>
    ServerName grpc.example.com
    Protocols h2 h2c http/1.1
    ProxyPass / h2c://127.0.0.1:9090/
</VirtualHost>
```

```bash
sudo a2ensite gl1-rpc.conf && sudo apache2ctl configtest && sudo systemctl reload apache2
sudo certbot --apache --redirect \
  -d rpc.example.com -d api.example.com -d evm.example.com -d wss.example.com -d grpc.example.com
```

Test:

```bash
curl -s https://rpc.example.com/status | jq -r .result.sync_info.latest_block_height
curl -s https://api.example.com/cosmos/base/tendermint/v1beta1/blocks/latest | jq -r .block.header.height
curl -s -X POST https://evm.example.com -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}'   # "0x1d" = 29
```

## Rate limit (recommended)

One abusive client can overload a public node. `mod_evasive` blocks an IP for 30 s when it floods you:

```bash
sudo DEBIAN_FRONTEND=noninteractive apt install -y --no-install-recommends libapache2-mod-evasive
sudo systemctl disable --now postfix 2>/dev/null; sudo systemctl mask postfix   # pulled in as a dependency, not needed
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

Add your own monitoring servers as extra `DOSWhitelist` lines.

## Share it

Once it is stable, add your endpoints to the [Cosmos chain-registry](https://github.com/cosmos/chain-registry/tree/master/genesisl1) (`genesisl1/chain.json`) and to [Chainlist](https://github.com/DefiLlama/chainlist) so wallets can find them.

Next: [7. Monitoring](07-monitoring.md)
