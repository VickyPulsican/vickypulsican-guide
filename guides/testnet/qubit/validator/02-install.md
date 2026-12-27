# 2. Build and install

```bash
cd $HOME && git clone https://github.com/Qubit-Labs-Inc/qubit-chain.git && cd qubit-chain
git checkout main        # or the release tag announced on Discord
cargo build --release --locked -p qubit-node
install -m 755 target/release/qubit-node /usr/local/bin/qubit-node
install -m 755 scripts/testnet/qubit-testnet.sh /usr/local/bin/qubit-testnet.sh
qubit-node --help | head -3
```

The help text starts with `qubit-node — post-quantum Layer-1 node`. `--locked` builds with exactly the library versions the team tested, and `-p qubit-node` builds only the node.
