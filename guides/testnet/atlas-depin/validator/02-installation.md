# 2. Installation

Atlas has no prebuilt binaries: build `atlasd` from source with **Go 1.25 or newer**.

```bash
GO_VER=1.26.5
wget -q https://go.dev/dl/go$GO_VER.linux-amd64.tar.gz -O /tmp/go.tgz
sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf /tmp/go.tgz && rm /tmp/go.tgz
echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.bashrc && source ~/.bashrc
go version
```

```bash
cd $HOME && rm -rf atlas
git clone https://github.com/atlas-depin/atlas.git && cd atlas
git checkout v0.1.0
make install
atlasd version
```

`v0.1.0` is the version the network runs (commit `a0d2fd0`). `v0.1.1` only renames the Go package and behaves the same. Newer commits on `main` change chain logic and must only be used when the team announces an upgrade in Discord.
