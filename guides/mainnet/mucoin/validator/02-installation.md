# 2. Installation (all versions, with Cosmovisor)

MuCoin has had **three on-chain upgrades** since genesis. A node that syncs from block 1 must run each binary in turn. **Cosmovisor** does the switching by itself at every upgrade height, so we prepare all four binaries once.

| Upgrade name | Binary tag |
|---|---|
| genesis (2026-07-15) | `rewards-v0.7.0` |
| `v0.54.4` | `rewards-v0.8.0` |
| `v0.55.0` | `rewards-v0.9.0` |
| `server-token-swap-v1` | `v0.10.0` (current) |

## Go

```bash
GO_VER=1.26.5
wget -q https://go.dev/dl/go$GO_VER.linux-amd64.tar.gz -O /tmp/go.tgz
sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf /tmp/go.tgz && rm /tmp/go.tgz
echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.bashrc && source ~/.bashrc
go version
```

## Build the four binaries

```bash
cd $HOME && rm -rf mucoin && git clone https://github.com/dasgrid/mucoin.git && cd mucoin
mkdir -p $HOME/mucoin-bin
for TAG in rewards-v0.7.0 rewards-v0.8.0 rewards-v0.9.0 v0.10.0; do
  git checkout -q $TAG && go build -o $HOME/mucoin-bin/mucoind-$TAG ./cmd/mucoind && echo "built $TAG"
done
ls -l $HOME/mucoin-bin
$HOME/mucoin-bin/mucoind-v0.10.0 version --long | head -3
```

## Cosmovisor

```bash
go install cosmossdk.io/tools/cosmovisor/cmd/cosmovisor@latest
cosmovisor version
export DAEMON_NAME=mucoind DAEMON_HOME=$HOME/.mucoin
```

The folders are filled in [step 3](03-configure.md), right after `init`.

> Only need the current version (for example to restore an existing node from a recent data copy)? Build just `v0.10.0` and use it directly: `cp $HOME/mucoin-bin/mucoind-v0.10.0 $HOME/go/bin/mucoind`.
