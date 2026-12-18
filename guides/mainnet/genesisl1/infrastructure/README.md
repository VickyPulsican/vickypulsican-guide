> Synced from the [GenesisL1-Infrastructure](https://github.com/VickyPulsican/GenesisL1-Infrastructure) repository. Edit it there.

<div align="center">

<img src="images/genesisl1-logo.png" alt="GenesisL1 Logo" width="150"/>

# GenesisL1 Infrastructure

Public infrastructure services operated by GenesisL1 Validator – **Vicky_Pulsican**

RPC • REST API • gRPC • EVM JSON-RPC • WSS • Future Snapshot Service

🌐 Website: [vickypulsican.com](https://vickypulsican.com)

</div>

This repository provides reliable public GenesisL1 infrastructure for developers, validators, wallets, explorers, dApps, and community members.

Two independent, redundant RPC nodes (RPC Node #1 and RPC Node #2) are maintained for higher availability — if one node is temporarily unavailable, the other can be used.

---

## 🚀 Public Endpoints

### 🖥️ RPC Node #1

| Service | Endpoint |
|---|---|
| RPC | https://rpc.gl1infra.online |
| REST API | https://api.gl1infra.online |
| gRPC | grpc.gl1infra.online:443 |
| EVM JSON-RPC | https://evm.gl1infra.online |
| WebSocket (WSS) | wss://wss.gl1infra.online |

**Examples:**
```bash
curl https://rpc.gl1infra.online/status

curl https://api.gl1infra.online/cosmos/base/tendermint/v1beta1/node_info

grpcurl grpc.gl1infra.online:443 list

curl -X POST https://evm.gl1infra.online \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'

wscat -c wss://wss.gl1infra.online \
  -x '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'
```

### 🖥️ RPC Node #2

| Service | Endpoint |
|---|---|
| RPC | https://rpc.vicky.gl1infra.online |
| REST API | https://api.vicky.gl1infra.online |
| gRPC | grpc.vicky.gl1infra.online:443 |
| EVM JSON-RPC | https://evm.vicky.gl1infra.online |
| WebSocket (WSS) | wss://wss.vicky.gl1infra.online |

**Examples:**
```bash
curl https://rpc.vicky.gl1infra.online/status

curl https://api.vicky.gl1infra.online/cosmos/base/tendermint/v1beta1/node_info

grpcurl grpc.vicky.gl1infra.online:443 list

curl -X POST https://evm.vicky.gl1infra.online \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'

wscat -c wss://wss.vicky.gl1infra.online \
  -x '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'
```

---

## 📦 Snapshot

**Status:** 🚧 Coming very soon

A public GenesisL1 snapshot service will be added once it has been fully tested and verified for production use.

---

## 📊 Infrastructure Status

### RPC Node #1
| Service | Endpoint | Status |
|---|---|---|
| RPC | https://rpc.gl1infra.online | ✅ Online |
| REST API | https://api.gl1infra.online | ✅ Online |
| gRPC | grpc.gl1infra.online:443 | ✅ Online |
| EVM JSON-RPC | https://evm.gl1infra.online | ✅ Online |
| WebSocket (WSS) | wss://wss.gl1infra.online | ✅ Online |

### RPC Node #2
| Service | Endpoint | Status |
|---|---|---|
| RPC | https://rpc.vicky.gl1infra.online | ✅ Online |
| REST API | https://api.vicky.gl1infra.online | ✅ Online |
| gRPC | grpc.vicky.gl1infra.online:443 | ✅ Online |
| EVM JSON-RPC | https://evm.vicky.gl1infra.online | ✅ Online |
| WebSocket (WSS) | wss://wss.vicky.gl1infra.online | ✅ Online |

| Snapshot | Coming Soon | 🚧 In Preparation |

---

## 🧪 Health Checks

**RPC**
```bash
curl -s https://rpc.gl1infra.online/status | jq '.result.sync_info'
curl -s https://rpc.vicky.gl1infra.online/status | jq '.result.sync_info'
```

**REST API**
```bash
curl -s https://api.gl1infra.online/cosmos/base/tendermint/v1beta1/node_info | jq
curl -s https://api.vicky.gl1infra.online/cosmos/base/tendermint/v1beta1/node_info | jq
```

**gRPC**
```bash
grpcurl grpc.gl1infra.online:443 list
grpcurl grpc.vicky.gl1infra.online:443 list
```

**EVM**
```bash
curl -s -X POST https://evm.gl1infra.online \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' | jq

curl -s -X POST https://evm.vicky.gl1infra.online \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' | jq
```

**WSS**
```bash
wscat -c wss://wss.gl1infra.online \
  -x '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'

wscat -c wss://wss.vicky.gl1infra.online \
  -x '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'
```

---

## 🛡️ Validator Information

| Field | Value |
|---|---|
| Validator Name | Vicky_Pulsican |
| Identity | DB008A038B4F1018 |
| Validator Address | genesisvaloper1hvan9p4ghg6xz26ksgw9vkhghkvxfq0shh60n2 |
| Website | https://vickypulsican.com |

---

## 📌 Notes

- All public infrastructure services are hosted on dedicated infrastructure servers.
- The infrastructure servers are independent from the validator server.
- Two independent RPC nodes are maintained for redundancy and higher availability.
- Services are monitored and maintained for stability and high availability.
- Additional infrastructure services (such as public snapshots) will be added in future updates.

---

## ❤️ Support

If these public endpoints are useful for your project or development, please consider:

- Using them in your applications
- Reporting any issues (open a GitHub issue)
- Sharing feedback or suggestions

Together we can help strengthen the GenesisL1 ecosystem.
