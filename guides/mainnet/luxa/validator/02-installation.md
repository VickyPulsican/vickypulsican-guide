# 2. Installation

## Go 1.25.0

```bash
ver="1.25.0"
wget "https://go.dev/dl/go$ver.linux-amd64.tar.gz"
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf "go$ver.linux-amd64.tar.gz"
rm "go$ver.linux-amd64.tar.gz"
echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> $HOME/.bash_profile
source $HOME/.bash_profile
go version   # go version go1.25.0 linux/amd64
```

## Build `luxad`

```bash
cd $HOME
git clone https://github.com/luxaecosystem/luxa-chain.git
cd luxa-chain
git checkout v1.0.0
git rev-parse --short HEAD   # ee7cb27
make install
```

> **Building on a server that already runs other nodes?** `make install` uses every CPU core for several minutes and can push the CPU to 99% and slow your other nodes down. Limit the build to 2 cores:
>
> ```bash
> sudo systemd-run --scope -p CPUQuota=200% env GOMAXPROCS=2 PATH=$PATH HOME=$HOME make install
> ```

## Check the binary

```bash
luxad version --long | grep -E '^(version|commit|go):'
```

```
commit: ee7cb271c4770fa6435aec937ffe513a082998a7
go: go version go1.25.0 linux/amd64
version: v1.0.0
```

Next: [3. Configure](03-configure.md)
