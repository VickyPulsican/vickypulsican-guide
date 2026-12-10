# 3. Stake and register

## Stake 100,000 RBNT

All nodes must stake **100,000 RBNT** before registering. Call `deposit(address payee)` on the staking contract with the RBNT as value, using your **reward address** as `payee`.

| Network | StakingEscrow contract |
|---|---|
| Mainnet | `0x818c3c113Ce240Ac92508f52F3DdDA675E6b6B9A` |

Always check the address on the [official staking page](https://vine.redbelly.network/nodes/staking/) before sending.

## Register the node

In the Redbelly Node Operator support portal, submit a registration request:

| Field | Example |
|---|---|
| Node hostname | `rbn.example.com` |
| Reward address | `0x…` (receives rewards) |
| Vote address | `0x…` (signs the node's transactions) |
| Consensus port | `1888` |
| Recovery port | `1111` |
| Discord handle | your handle |

The support team reviews it and sends you a **node ID**. You need that ID in the next step.

> The ports you register must match your firewall. If you change them later, tell Redbelly support.
