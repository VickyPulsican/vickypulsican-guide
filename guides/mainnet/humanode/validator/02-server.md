# 2. Prepare the server

Log in to the fresh Ubuntu 24.04 VPS as `root`.

## Update and basic tools

```bash
apt update && apt upgrade -y
apt install -y curl jq ufw
```

## Correct time (NTP)

```bash
timedatectl set-ntp true
timedatectl status | grep -E "synchronized|NTP service"
```

You want `System clock synchronized: yes` and `NTP service: active`.

## SSH key login

On your PC (skip if you already have a key):

```bash
ssh-keygen -t ed25519
ssh-copy-id root@YOUR_VPS_IP
```

Test that `ssh root@YOUR_VPS_IP` works without a password. The Launcher uses this key.

## Firewall

Only SSH and the peer-to-peer port need to be open. **Keep the RPC port 9944 closed**: the Launcher reaches it through a tunnel.

```bash
ufw allow 22/tcp
ufw allow 30333/tcp
ufw enable
ufw status
```

## Optional: separate data disk

If the node data goes on an extra disk (for example `/data`), mount it now and add it to `/etc/fstab` so it comes back after a reboot. The watchdog in [step 5](05-keep-running.md) waits for this mount before it starts the node.

Next: [Install with the Launcher](03-launcher.md)
