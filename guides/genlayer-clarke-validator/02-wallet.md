# 2. Wallet & stake

GenLayer uses three addresses:

| Address | What it is |
|---|---|
| **Owner** | Your account. Holds and controls the stake. Keep it safe. |
| **Operator** | Hot key on the server. Signs consensus duties. Needs a little GEN for gas. |
| **Validator wallet** | A contract created on registration. Goes into `config.yaml`. Has no private key. |

## 1. Check the network

```bash
genlayer staking epoch-info --network testnet-clarke
```

## 2. Get funds

Send your **owner** address to the team (Deckard bot) for the 42,000 GEN self-stake + gas.
To see the address before funding, start the wizard — it creates the owner account first and stops at the balance check:

```bash
genlayer staking wizard --network testnet-clarke
```

> The wizard creates an **encrypted keystore**, not a seed phrase. Your backup = keystore file + password:
> `~/.genlayer/keystores/<name>.json`

## 3. Run the wizard

```bash
genlayer staking wizard --network testnet-clarke
```

Answers:

| Prompt | Answer |
|---|---|
| Owner account | Your existing owner account |
| Funding source | Your wallet |
| Separate operator address? | **Yes** |
| Operator setup | Create new operator account |
| Export keystore filename | Default is fine — note the path |
| Export password | Remember it — the node uses it (`GENLAYERNODE_PASSWORD`) |
| Stake amount | Total must reach **42,000 GEN**; keep some GEN for gas |
| Identity | Moniker, website, **logo = direct image URL**, socials |

At the end the wizard prints the **Validator Wallet**, **Owner** and **Operator** addresses. Save all three.

## 4. Fund the operator

The operator pays gas for duties. Always add the `gen` suffix — a bare number is sent in **wei**.

```bash
genlayer account send <OPERATOR_ADDRESS> 10gen --network testnet-clarke
genlayer account show --account <OPERATOR_NAME> --network testnet-clarke
```

## 5. Top up stake later

```bash
genlayer staking validator-deposit <VALIDATOR_WALLET> \
  --amount <N>gen --account <OWNER_NAME> --network testnet-clarke
genlayer staking validator-info <VALIDATOR_WALLET> --network testnet-clarke
```

> In Epoch 0, deposits count immediately. Later epochs: a deposit becomes stake at the next epoch.

## 6. Update identity

`set-identity` **replaces the whole identity** — pass every field, not just the one you change.

```bash
genlayer staking set-identity <VALIDATOR_WALLET> --account <OWNER_NAME> --network testnet-clarke \
  --moniker "..." --logo-uri "https://.../logo.png" --website "..." --description "..." \
  --email "..." --twitter "..." --telegram "..." --github "..."
```

## Backup checklist

- [ ] Owner keystore + password
- [ ] Operator keystore (CLI) + password
- [ ] Exported operator keystore + export password
- [ ] age private key (step 6)
- [ ] Passwords stored **separately** from the files

Next: [Install →](03-install.md)
