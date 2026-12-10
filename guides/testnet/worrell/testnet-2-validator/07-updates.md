# 7. Updates

Upgrades are scheduled by governance with a **name** and a **height**, and listed in the official [UPGRADES.md](https://github.com/worrellchain/worrell/blob/main/docs/UPGRADES.md). Reminders come on [t.me/worrellvalidators](https://t.me/worrellvalidators).

| Upgrade | From | Height | Status |
|---|---|---|---|
| `v0.2.1` (security patch, CometBFT 0.38.27 / SDK 0.53.9) | `v0.2.0` | `534400` | scheduled by proposal #4 for 2026-12-11 |

The rule: **replace the binary only after the node has stopped at the height**. A node started with the new binary earlier refuses to run (`BINARY UPDATED BEFORE TRIGGER`).

## Manual

```bash
# before the height: download and verify into a separate folder
cd $HOME && VER=v0.2.1
curl -LO https://github.com/worrellchain/worrell/releases/download/$VER/${VER}_linux_amd64.tar.gz
curl -LO https://github.com/worrellchain/worrell/releases/download/$VER/release_checksum
sha256sum -c release_checksum --ignore-missing
mkdir -p $HOME/worrell-$VER && tar -xzf ${VER}_linux_amd64.tar.gz -C $HOME/worrell-$VER

# after the log says: UPGRADE "v0.2.1" NEEDED at height: 534400
sudo systemctl stop worrelld
cp $HOME/worrell-$VER/worrelld $(which worrelld)
sudo systemctl start worrelld && journalctl -u worrelld -f -o cat
```

## Automatic (watcher, run as root in `screen`)

```bash
cat > $HOME/worrell-upgrade.sh << 'WATCH'
#!/bin/bash
NAME=v0.2.1; NEW=$HOME/worrell-v0.2.1/worrelld; BIN=$(which worrelld)
START=$(date '+%F %T')
until journalctl -u worrelld --since "$START" --no-pager | grep -q "UPGRADE \"$NAME\" NEEDED"; do sleep 5; done
systemctl stop worrelld; cp "$NEW" "$BIN"; systemctl start worrelld
echo "$(date '+%F %T') upgraded to $($BIN version)"
WATCH
chmod +x $HOME/worrell-upgrade.sh
screen -S worrell-upgrade -dm bash -c "$HOME/worrell-upgrade.sh > $HOME/worrell-upgrade.log 2>&1"
```

Check after the height: `worrelld version` shows `v0.2.1` and the height keeps moving.
