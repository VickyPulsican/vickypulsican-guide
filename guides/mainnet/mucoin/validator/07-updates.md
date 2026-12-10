# 7. Updates

New versions are tagged on [dasgrid/mucoin](https://github.com/dasgrid/mucoin/tags) and scheduled by a governance software-upgrade proposal with a **name** and a **height**.

With Cosmovisor, prepare the next binary **before** the height; Cosmovisor switches by itself:

```bash
NAME=<upgrade-name>          # from the proposal: mucoind q upgrade plan
TAG=<release-tag>
cd $HOME/mucoin && git fetch --tags && git checkout $TAG
mkdir -p $HOME/.mucoin/cosmovisor/upgrades/$NAME/bin
go build -o $HOME/.mucoin/cosmovisor/upgrades/$NAME/bin/mucoind ./cmd/mucoind
$HOME/.mucoin/cosmovisor/upgrades/$NAME/bin/mucoind version
```

After the height: `readlink $HOME/.mucoin/cosmovisor/current` shows the new folder, and the node keeps signing.

Proposals: `mucoind q gov proposals` · pending plan: `mucoind q upgrade plan`
