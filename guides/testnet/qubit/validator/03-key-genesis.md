# 3. Key and genesis

This guide keeps everything in one folder, `/var/lib/qubit/node` (the official script's default is `~/.qubit`; both work).

```bash
export QUBIT_HOME=/var/lib/qubit/node
qubit-testnet.sh init
```

It creates `validator.key` (mode 600) and prints:

* a long public line starting with `dsa=...` and a short fingerprint. Its first 16 characters (after `dsa=`) are your **validator id** in the node's metrics;
* your **account address**, where testnet coins are sent.

**Back up `validator.key` now**, privately and offline (an encrypted copy, never a chat, cloud drive or Git). It is your balance, bond and rewards at once, and it cannot be recovered. It must never run on two machines at the same time.

## Genesis

Download the launch file from the link in the official [Run a node](https://github.com/Qubit-Labs-Inc/qubit-chain/blob/main/docs/RUN_A_NODE.md) table and check it:

```bash
curl -fsSL <genesis link from the official page> -o $QUBIT_HOME/genesis.txt
qubit-node genesis check $QUBIT_HOME/genesis.txt
```

The printed **chain id must match** the one on the official page. If it differs, stop: wrong file or wrong network (or the testnet was reset, look for an announcement).
