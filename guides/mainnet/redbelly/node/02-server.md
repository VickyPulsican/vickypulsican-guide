# 2. Server, domain and firewall

## Base packages

```bash
sudo apt update && sudo DEBIAN_FRONTEND=noninteractive apt -y upgrade
sudo apt install -y curl unzip cron jq bc ufw
```

## Domain

Point an **A record** for your node name (example `rbn.example.com`) to the server IP. If you use Cloudflare, keep it **DNS only (grey cloud)**: consensus traffic must reach the server directly.

```bash
nslookup rbn.example.com     # must show your server IP
```

## Firewall

| Port | Protocol | Use |
|---|---|---|
| 22 | TCP | SSH |
| 80 | TCP | Let's Encrypt issue / renew |
| **1888** | TCP | Consensus (default) |
| **1111** | TCP | Recovery / block download (default) |
| 6540 | UDP | Optional status server (only if you enable it in the installer) |

```bash
sudo ufw allow 22
sudo ufw allow 80
sudo ufw allow 1888
sudo ufw allow 1111
# sudo ufw allow 6540/udp   # only if you enable the status server
sudo ufw enable
```

Keep the node's JSON-RPC (8545) on `127.0.0.1`. You do not need to expose it to run a node.

## SSL certificate

The installer can create the certificate for you. If port 80 is already used by Apache or Nginx on the same server, issue it through that web server instead of the standalone mode:

```bash
sudo apt install -y certbot python3-certbot-apache   # or python3-certbot-nginx
sudo certbot certonly --apache -d rbn.example.com -m you@example.com --agree-tos -n
```

and give the installer the paths `/etc/letsencrypt/live/rbn.example.com/fullchain.pem` and `privkey.pem`. Renewal is covered in [step 7](07-maintenance.md).
