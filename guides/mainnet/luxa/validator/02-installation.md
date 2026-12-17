# 2. Installation

## Go 1.25.0 (only to build from source)

Skip this if you use the official release binary (Option A below).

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

## Install `luxad` v2.0.0

The chain runs **v2.0.0** since block **720000** (16 Dec 2026). A new node starts directly on v2.0.0 with state sync ([step 4](04-state-sync.md)).

v2.0.0 uses CosmWasm v2, so it needs **two files**: the `luxad` binary and the matching `libwasmvm.x86_64.so` (wasmvm v2.2.9). The official release ships both, with checksums.

### Option A: official release (recommended)

```bash
mkdir -p $HOME/luxa-v2.0.0 && cd $HOME/luxa-v2.0.0
U=https://github.com/luxaecosystem/luxa-chain/releases/download/v2.0.0
for f in luxad libwasmvm.x86_64.so SHA256SUMS.txt; do curl -fLO $U/$f; done
sha256sum -c SHA256SUMS.txt --ignore-missing     # both files must say OK
sudo install -m 755 luxad /usr/local/bin/luxad
sudo install -m 755 libwasmvm.x86_64.so /lib/libwasmvm.x86_64.so
sudo ldconfig
```

The release binary looks for the library in `/lib`, so it must go exactly there.

### Option B: build from source

```bash
cd $HOME
git clone https://github.com/luxaecosystem/luxa-chain.git
cd luxa-chain
git checkout v2.0.0
grep '^go ' go.mod                # use at least this Go version
make install
```

> **Building on a server that already runs other nodes?** `make install` uses every CPU core for several minutes and can push the CPU to 99% and slow your other nodes down. Limit the build to 2 cores:
>
> ```bash
> sudo systemd-run --scope -p CPUQuota=200% env GOMAXPROCS=2 PATH=$PATH HOME=$HOME make install
> ```

## Check the binary and the library

```bash
luxad version --long | grep -E '^(version|commit|cosmos_sdk_version)|wasm'
ldd $(which luxad) | grep wasmvm
```

```
- github.com/CosmWasm/wasmd@v0.54.10
- github.com/CosmWasm/wasmvm/v2@v2.2.9
commit: be7020e20dac15a893445b51dd1747c4f9380bec
cosmos_sdk_version: v0.50.15
version: v2.0.0
libwasmvm.x86_64.so => /lib/libwasmvm.x86_64.so
```

If `ldd` shows `not found`, or a path with `wasmvm@v1.5.0`, the old v1 library is being used: install the v2 library as in Option A.

Next: [3. Configure](03-configure.md)
