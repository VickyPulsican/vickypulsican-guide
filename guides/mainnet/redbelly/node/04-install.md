# 4. Install and start

## Get the installer

Download `rbn-installer.run` from the article in the Redbelly support portal, then copy it to the server:

```bash
scp rbn-installer.run root@<server-ip>:/root/
```

## Run it

```bash
cd /root
chmod +x rbn-installer.run
sudo ./rbn-installer.run
```

The installer shows what it will do; confirm with `y`. It then asks for:

| Prompt | Answer |
|---|---|
| SSL certificate | let it create one, or give your own `fullchain.pem` / `privkey.pem` paths (must be readable by every user) |
| Node ID | the ID from registration |
| Consensus / recovery ports | `1888` / `1111` (as registered) |
| Status server | optional (UDP 6540), needed only for the official status dashboard |
| **Signing key** | private key of your **vote / signing address**, **without `0x`** (input is hidden) |

## What it creates

| Item | Path |
|---|---|
| Binary | `/opt/redbelly/rbbc` |
| Data | `/opt/redbelly/rbn` |
| Config, keys, certs | `/etc/redbelly/` (`.privatekey` = signing key, `.identitykey` = node identity, `certs/<domain>/`) |
| Service | `/etc/systemd/system/redbelly.service`, runs as user `rbnuser` |
| Logs | `/var/log/redbelly/rbn_logs/rbbc_logs.log` and `rbbc_logs_error.log` |

The service starts by itself. Main flags it sets (for reference, do not edit unless support asks):

```text
rbbc run --mainnet --nodeId=<id> --tls --tls.cert=/etc/redbelly/certs/<domain>/fullchain.pem
  --tls.key=/etc/redbelly/certs/<domain>/privkey.pem --voting.file=/etc/redbelly/.privatekey
  --tls.privKeyFile=/etc/redbelly/.identitykey --dbft.port=1888 --downloader.port=1111
  --datadir=/opt/redbelly/rbn --gcmode=archive --http --http.addr=127.0.0.1 --http.port=8545
  --prometheus.addr=127.0.0.1 --prometheus.port=8080 --metrics --metrics.port=9080
```

> **Back up `/etc/redbelly/.privatekey` and `/etc/redbelly/.identitykey` offline right now.** They are not recreated from a seed phrase. Never put them on GitHub or in a chat.

Uninstall (removes data and synced blocks, keeps Let's Encrypt certs): `sudo ./rbn-installer.run -- --uninstall`
