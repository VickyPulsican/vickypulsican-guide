<p align="center"><img src="images/genesisl1.png" width="96" alt="GenesisL1"></p>

# GenesisL1 Validator

Step-by-step guide to run a **GenesisL1 mainnet** validator and a public RPC node, tested on mainnet by **Vicky_Pulsican**.

| | |
|---|---|
| Network | GenesisL1 mainnet · chain-id `genesis_29-2` · EVM chain ID `29` |
| Binary | `genesisd` **v1.6.2.1** (commit `eee4839`), from [GenesisL1/genesis-crypto](https://github.com/GenesisL1/genesis-crypto) |
| Go | 1.23.12 to 1.25.x only (1.26+ cannot build it) |
| Cosmos SDK | 0.50 (Cronos fork, EVM built in) |
| Token | `L1` · base denom `el1` · 18 decimals |
| Validator | **Vicky_Pulsican** · `genesisvaloper1hvan9p4ghg6xz26ksgw9vkhghkvxfq0shh60n2` · 5% · [Stake](https://ping.pub/genesisL1/staking/genesisvaloper1hvan9p4ghg6xz26ksgw9vkhghkvxfq0shh60n2) |
| Official | [genesisl1.com](https://genesisl1.com) · [X](https://x.com/genesis_L1) · [Telegram](https://t.me/Genesis_L1) · [Explorer (ping.pub)](https://ping.pub/genesisL1) |

## Public endpoints (GL1Infra)

Free to use, HTTPS, CORS enabled. Listed in the Cosmos chain-registry and on Chainlist.

| Service | Endpoint |
|---|---|
| RPC | `https://rpc.gl1infra.online` |
| REST API | `https://api.gl1infra.online` |
| gRPC | `grpc.gl1infra.online:443` |
| EVM JSON-RPC | `https://evm.gl1infra.online` |
| WebSocket | `wss://wss.gl1infra.online` |
| Peers | Fetched automatically by `utils/fetch/peers.sh` ([step 3](03-configure.md)) |

## Steps

1. [Requirements](01-requirements.md)
2. [Install](02-install.md)
3. [Configure](03-configure.md)
4. [Sync and run](04-sync.md)
5. [Create the validator](05-validator.md)
6. [Public RPC node](06-public-rpc.md)
7. [Monitoring](07-monitoring.md)
8. [Upgrades](08-upgrades.md)
9. [Troubleshooting](09-troubleshooting.md)

## Related

- [GenesisL1 Validator Monitor Bot](https://github.com/VickyPulsican/GenesisL1-validator-monitor-bot): Telegram alerts for your validator
- [API Watchtower](https://github.com/VickyPulsican/api-watchtower): uptime checks for GenesisL1 APIs
- [GenesisL1 Infrastructure](https://github.com/VickyPulsican/GenesisL1-Infrastructure): the GL1Infra public endpoints in detail

---

Maintained by **Vicky_Pulsican** · [vickypulsican.com](https://vickypulsican.com) · GitHub [@VickyPulsican](https://github.com/VickyPulsican)
