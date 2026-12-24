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
| Config, keys, certs | `/etc/redbelly/` (`.privatekey` = signing key, `.identitykey` = node identity, `.blsprivkey` = BLS key for superblock signatures, `certs/<domain>/`) |
| Service | `/etc/systemd/system/redbelly.service`, runs as user `rbnuser` |
| Logs | `/var/log/redbelly/rbn_logs/rbbc_logs.log` and `rbbc_logs_error.log` |

The service starts by itself. Main flags it sets (for reference, do not edit unless support asks):

```text
rbbc run --mainnet --nodeId=<id> --tls --tls.cert=/etc/redbelly/certs/<domain>/fullchain.pem
  --tls.key=/etc/redbelly/certs/<domain>/privkey.pem --voting.file=/etc/redbelly/.privatekey
  --tls.privKeyFile=/etc/redbelly/.identitykey --bls.privKeyFile=/etc/redbelly/.blsprivkey
  --dbft.port=1888 --downloader.port=1111
  --datadir=/opt/redbelly/rbn --gcmode=archive --http --http.addr=127.0.0.1 --http.port=8545
  --prometheus.addr=127.0.0.1 --prometheus.port=8080 --metrics --metrics.port=9080
```

> **Back up `/etc/redbelly/.privatekey`, `/etc/redbelly/.identitykey` and `/etc/redbelly/.blsprivkey` offline right now.** They are not recreated from a seed phrase. Never put them on GitHub or in a chat.

## Since Coogee: the BLS key flag (important)

Since the Coogee upgrade (15 December 2026) a governor signs the last block of each superblock it decides with its **BLS key**. The node's own help text (`rbbc run --help`) says about `--bls.privKeyFile`: *"Unset, the node signs nothing."* A node that was installed before Coogee, or whose service file was edited by hand, may be missing this flag. As a governor it would then sign nothing, which risks faulty downgrades and losing its seat.

**Check** (read only):

```bash
/opt/redbelly/rbbc --version
ls -la /etc/redbelly/.blsprivkey
grep -o -- '--bls.privKeyFile=[^ ]*' /etc/systemd/system/redbelly.service || echo "no bls flag in service"
/opt/redbelly/rbbc deriveBlsPubKey /etc/redbelly/.blsprivkey
```

The last command prints your BLS public key. It must be **exactly** the BLS Public Key shown for your node in the [Node Operator dApp](https://node-ops.dapp.redbelly.network/) (Node Details). The node signs only while the two match.

**Fix**, only if the flag is missing, the key matches and your node is a **candidate** (not a governor) right now. It backs up the service file, adds the flag, restarts the node and puts the old file back if the node does not stay up:

```bash
F=/etc/systemd/system/redbelly.service; BAK=/root/redbelly.service.bak-bls-$(date +%s); cp -a "$F" "$BAK"
grep -q -- '--bls.privKeyFile' "$F" || sed -i 's|--tls.privKeyFile="/etc/redbelly/.identitykey"|& --bls.privKeyFile="/etc/redbelly/.blsprivkey"|' "$F"
grep -o -- '--bls.privKeyFile=[^ ]*' "$F" || { echo "flag not added: edit $F by hand"; cp -a "$BAK" "$F"; }
sudo systemctl daemon-reload && sudo systemctl restart redbelly && sleep 60
if systemctl is-active --quiet redbelly && [ "$(systemctl show -p NRestarts --value redbelly)" = "0" ]; then echo "NODE OK"; else echo "FAILED - restoring"; cp -a "$BAK" "$F"; systemctl daemon-reload; systemctl restart redbelly; fi
```

If your service file writes the path without quotes, the `sed` line does not match and the script says so: add `--bls.privKeyFile=/etc/redbelly/.blsprivkey` after the `--tls.privKeyFile` flag by hand. If `.blsprivkey` is missing, or the key does not match the dApp, stop and ask Redbelly support. Confirm the node is synced afterwards with [step 5](05-verify.md). `Flag --tls has been deprecated` in the log is only a notice.

Uninstall (removes data and synced blocks, keeps Let's Encrypt certs): `sudo ./rbn-installer.run -- --uninstall`
