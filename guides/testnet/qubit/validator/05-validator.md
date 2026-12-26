# 5. Become a validator

1. **Get testnet coins:** post your **account address** (from step 3, never the key file) in the Qubit [Discord](https://discord.gg/QTYzNhs2M9).
2. **Check the balance** (any seed's RPC works, `<seed-ip>:10400`, or your own `127.0.0.1:10400`):
   ```bash
   export QUBIT_HOME=/var/lib/qubit/node
   qubit-testnet.sh balance 127.0.0.1:10400
   ```
3. **Bond.** Whole coins; the minimum is a little over 10,000 (0.001% of supply, it creeps up as coins are minted), so bond a bit more:
   ```bash
   qubit-testnet.sh bond 12000 127.0.0.1:10400
   ```
4. **Wait for the next epoch.** Your key is seated and the node starts voting:
   ```bash
   qubit-testnet.sh status 127.0.0.1:10400      # should say active
   curl -s localhost:11400/metrics | grep -E '^qubit_is_validator |validator_active\{'
   ```

**Rewards** land in the same address every epoch but are **not bonded automatically**. Bond them yourself from time to time with the same `bond` command. Unbonding takes the unbonding period (21 days on the real settings).

Validators are known by their key for now; public names are on the team's list.
