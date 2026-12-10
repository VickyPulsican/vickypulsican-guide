# 2. Installation

Worrell ships statically linked binaries (no system libraries needed). From height `534400` (upgrade of 11 December 2026) the network runs **`v0.2.1`**; before that height it runs `v0.2.0`.

```bash
cd $HOME
VER=v0.2.1
curl -LO https://github.com/worrellchain/worrell/releases/download/$VER/${VER}_linux_amd64.tar.gz
curl -LO https://github.com/worrellchain/worrell/releases/download/$VER/release_checksum
sha256sum -c release_checksum --ignore-missing      # must print: v0.2.1_linux_amd64.tar.gz: OK
mkdir -p $HOME/go/bin && tar -xzf ${VER}_linux_amd64.tar.gz -C $HOME/go/bin worrelld
echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.bashrc && source ~/.bashrc
worrelld version --long | grep -E '^(version|commit|cosmos_sdk_version):'
```

Expected: `version: v0.2.1`, `commit: e2af4dc8e1c66d21cc5525af34cd8f22b6f63eb6`, `cosmos_sdk_version: v0.53.9`.

| Tarball | sha256 |
|---|---|
| `v0.2.1_linux_amd64.tar.gz` | `3c6102d7c6da9fe7fe6606e66035c55458d5318619bd3994c84b2b208706ce68` |
| `v0.2.1_linux_arm64.tar.gz` | `d29408f9a20ca43f1e2e315651e01f40ef982edc426ffe7efa310c6aa7e1f46e` |

> Build from source instead: Go 1.26.10, then `git clone https://github.com/worrellchain/worrell && cd worrell && git checkout v0.2.1 && make install`.

**Which version?** With state sync ([step 4](04-sync.md)) you start directly with `v0.2.1`. Syncing from block 1 instead needs `v0.2.0` until height 534400, then `v0.2.1` (see [step 7](07-updates.md)).
