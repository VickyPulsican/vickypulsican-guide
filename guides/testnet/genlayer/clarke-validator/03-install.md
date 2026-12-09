# 3. Install

We install under `/opt/genlayer` (NVMe). Use any path on SSD/NVMe.

## 1. Download

```bash
mkdir -p /opt/genlayer && cd /opt/genlayer
export version=v0.6.1
base=https://storage.googleapis.com/gh-af/genlayer-node/bin/amd64/${version}
wget ${base}/genlayer-node-linux-amd64-${version}.tar.gz
wget ${base}/genlayer-node_${version}_SHA256SUMS ${base}/genlayer-node_${version}_SHA256SUMS.sigstore.json
```

## 2. Verify (do not skip)

```bash
cosign verify-blob \
  --bundle "genlayer-node_${version}_SHA256SUMS.sigstore.json" \
  --certificate-identity-regexp '^https://github\.com/genlayerlabs/genlayer-node/\.github/workflows/release-package\.yml@' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  "genlayer-node_${version}_SHA256SUMS"
sha256sum -c "genlayer-node_${version}_SHA256SUMS" --ignore-missing
```

Expected: `Verified OK` and `...tar.gz: OK`. If either fails, delete and download again.

## 3. Extract + GenVM setup

```bash
mkdir -p ${version}
tar -xzf genlayer-node-linux-amd64-${version}.tar.gz -C ./${version} --strip-components=1
cd /opt/genlayer/${version}
python3 ./opt/genvm/current/bin/setup.py
rm ../genlayer-node-linux-amd64-${version}.tar.gz
```

Expected last line: `check-install succeeded for all executors`.

> If you ever **move** this folder, run `setup.py` again in the new location.

## 4. Clarke protocol manifest

```bash
mkdir -p configs/node
curl -fsSL https://docs.genlayer.com/validators/clarke.protocol-manifest.json -o configs/node/protocol-manifest.json
ls configs/node/    # config.yaml (sample) + protocol-manifest.json
```

Next: [Configure →](04-config.md)
