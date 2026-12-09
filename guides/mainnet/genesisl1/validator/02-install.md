# 2. Install

## Go (1.23.12 to 1.25.x)

`genesisd` v1.6.2.1 builds only with **Go 1.23.12 to 1.25.x**. Go 1.26 and later cannot compile it, and a binary built with other Unicode tables refuses to run. The official binaries use **go1.23.12**, so we use the same.

```bash
ver="1.23.12"
wget "https://go.dev/dl/go$ver.linux-amd64.tar.gz"
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf "go$ver.linux-amd64.tar.gz"
rm "go$ver.linux-amd64.tar.gz"
echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> $HOME/.bash_profile
source $HOME/.bash_profile
go version   # go version go1.23.12 linux/amd64
```

> Already have a newer Go for other chains? Keep it and build with `GOTOOLCHAIN=go1.23.12 make install`: Go downloads 1.23.12 for this build only.

## Build `genesisd`

```bash
cd $HOME
git clone https://github.com/GenesisL1/genesis-crypto.git
cd genesis-crypto
git fetch --tags
git checkout v1.6.2.1
git rev-parse --short HEAD   # eee4839
make install
```

## Check the binary

```bash
genesisd version --long | grep -E '^(version|commit|go):'
```

Expected:

```
commit: eee4839
go: go version go1.23.12 linux/amd64
version: v1.6.2.1
```

If `genesisd` is not found, run `source ~/.bashrc` (or `source ~/.bash_profile`).

> Every validator must run the same code from the published commit. A different build can stop your node with an **app-hash mismatch**.

Next: [3. Configure](03-configure.md)
