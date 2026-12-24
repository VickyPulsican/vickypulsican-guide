# 7. Maintenance

## Software updates

Redbelly announces new versions in the node operator Discord and support portal. Governors must **deploy a new release within 5 days** and check its hash against at least two trusted sources. Update with the new installer from the portal:

```bash
chmod +x rbn-installer.run
sudo ./rbn-installer.run          # keeps data and keys, answers as before
sudo systemctl status redbelly
```

Watch the logs and the block height for a few minutes after every update ([step 5](05-verify.md)).

## SSL renewal

Certbot renews `/etc/letsencrypt/live/<domain>/`, but the node reads its own copy in `/etc/redbelly/certs/<domain>/`. Add a deploy hook so every renewal is copied and the node restarted:

```bash
D=rbn.example.com
sudo tee /etc/letsencrypt/renewal-hooks/deploy/redbelly.sh > /dev/null <<EOF2
#!/bin/bash
mkdir -p /etc/redbelly/certs/$D
cp -L /etc/letsencrypt/live/$D/fullchain.pem /etc/letsencrypt/live/$D/privkey.pem /etc/redbelly/certs/$D/
chmod 644 /etc/redbelly/certs/$D/*.pem
systemctl restart redbelly
EOF2
sudo chmod +x /etc/letsencrypt/renewal-hooks/deploy/redbelly.sh
sudo certbot renew --dry-run
```

Check the days left any time:

```bash
sudo openssl x509 -enddate -noout -in /etc/redbelly/certs/$D/fullchain.pem
```

## Logs

The node log grows fast. Rotate it daily, at most 1 GB per file:

```bash
sudo tee /etc/logrotate.d/rbbc_logs > /dev/null <<'EOF2'
/var/log/redbelly/rbn_logs/rbbc_logs.log {
    daily
    size 1G
    rotate 10
    copytruncate
    missingok
    notifempty
    compress
    delaycompress
}
EOF2
```

## Backups

Keep offline (never on GitHub or in a chat):

| File | Why |
|---|---|
| `/etc/redbelly/.privatekey` | signing key of the vote address |
| `/etc/redbelly/.identitykey` | node identity used for TLS / peers |
| `/etc/redbelly/.blsprivkey` | BLS key a governor signs superblocks with (since Coogee) |
| reward + vote address seed phrases | funds and stake |

## Moving to a new server

1. Tell Redbelly at least 3 days before (planned downtime).
2. Set up the new server (steps 2 and 4) with the same domain; point DNS to the new IP.
3. Stop the old node **before** the new one starts with the same keys: `sudo systemctl stop redbelly && sudo systemctl disable redbelly`.
4. Restore `.privatekey` / `.identitykey` / `.blsprivkey`, check the service has `--bls.privKeyFile` ([step 4](04-install.md#since-coogee-the-bls-key-flag-important)), and start. Confirm with [step 5](05-verify.md).
5. If the hostname or ports change, update the registration with support.

## Stop hosting

Request removal in the Node Operator portal. The node must stay online during the cooling-off period (up to 14 days); unvested sign-up bonus coins are forfeited.
