# 2. Installation

NexaRail ships pre-built binaries. You need **two**:

| Binary | Used for |
|---|---|
| genesis binary (`mainnet-genesis-nexarail-mainnet-2` release) | blocks 1 → 989999 |
| `v0.1.1-mainnet2-fundsafety` | from block 990000 on (current) |

Check your CPU type first: `uname -m` → `x86_64` = amd64, `aarch64` = arm64.

```bash
mkdir -p $HOME/go/bin $HOME/nexarail-bin && cd $HOME/nexarail-bin
REL=https://github.com/Bookings-cpu/nexarail/releases/download

# genesis binary (sync from block 1)
curl -L -o nexaraild-genesis $REL/mainnet-genesis-nexarail-mainnet-2/nexaraild-linux-amd64
# upgrade binary (height 990000)
curl -L -o nexaraild-v0.1.1 $REL/v0.1.1-mainnet2-fundsafety/nexaraild-linux-amd64
chmod +x nexaraild-*

sha256sum nexaraild-*      # compare with SHA256SUMS on each release page
./nexaraild-genesis version
./nexaraild-v0.1.1 version

cp nexaraild-genesis $HOME/go/bin/nexaraild    # start with the genesis binary
```

If `$HOME/go/bin` is not in your `PATH`: `echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.bashrc && source ~/.bashrc`

> Prefer to build from source? `git clone https://github.com/Bookings-cpu/nexarail && cd nexarail && git checkout <tag> && make build` (Go 1.22+). Build both tags the same way.
