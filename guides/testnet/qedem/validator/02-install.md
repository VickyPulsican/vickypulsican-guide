# 2. Install

Run as **root**.

```bash
apt update && apt install -y curl jq python3
adduser --disabled-password --gecos "" qedem      # the node runs as its own user, never as root
```

## Binary

Take the current release name and SHA-256 from the [official validator guide](https://github.com/qedem-network/qedem/blob/main/docs/VALIDATOR_GUIDE.md) (step 2) or the release's `SHA256SUMS`. At the time of writing:

```bash
REL=https://github.com/qedem-network/qedem/releases/download/testnet-2
SHA=a4f731956e3818669210edc4773fa6e130384b1d0bd6755f322beb1cf16cef00

curl -fLo /tmp/ownershipd-pq.gz $REL/qedemd-linux-amd64.gz
echo "$SHA  /tmp/ownershipd-pq.gz" | sha256sum -c -        # must print OK
gunzip -c /tmp/ownershipd-pq.gz > /usr/local/bin/ownershipd-pq
chmod 755 /usr/local/bin/ownershipd-pq && rm /tmp/ownershipd-pq.gz
ownershipd-pq version
```

**Stop if `sha256sum` does not print `OK`.**

> The binary is called `ownershipd-pq`: Ownership Network was the project's working name.

## Firewall

Only SSH and P2P are open. RPC, REST, gRPC and the EVM JSON-RPC stay on `127.0.0.1`.

```bash
ufw allow OpenSSH
ufw allow 26656/tcp          # or your own P2P port from step 3
ufw enable
```
