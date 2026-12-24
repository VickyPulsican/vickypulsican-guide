# 5. Verify

```bash
pgrep rbbc                                   # process running?
sudo systemctl status redbelly               # service state
sudo tail -f /var/log/redbelly/rbn_logs/rbbc_logs.log
sudo tail -f /var/log/redbelly/rbn_logs/rbbc_logs_error.log
```

## Synced?

Compare your block with the network:

```bash
rpc() { curl -s -k "$1" -H 'Content-Type: application/json' -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' | jq -r .result | xargs printf "%d\n"; }
echo "network: $(rpc https://governors.mainnet.redbelly.network)"
echo "node:    $(rpc https://localhost:8545)"
```

`eth_syncing` must return `false`:

```bash
curl -s -k https://localhost:8545 -H 'Content-Type: application/json' -d '{"jsonrpc":"2.0","method":"eth_syncing","params":[],"id":1}' | jq .result
```

## Ready to sign as a governor?

Since Coogee a governor needs its BLS key. Both lines must print something, and the key must match the BLS Public Key in the Node Operator dApp:

```bash
grep -o -- '--bls.privKeyFile=[^ ]*' /etc/systemd/system/redbelly.service
/opt/redbelly/rbbc deriveBlsPubKey /etc/redbelly/.blsprivkey
```

If the first line prints nothing, follow [step 4](04-install.md#since-coogee-the-bls-key-flag-important). You can also check your node in the [explorer](https://explorer.vickypulsican.com/#/redbelly/nodes): its card shows whether the identity key and BLS key are registered and whether the node is put forward for the governor draw.

## Candidate or governor?

```bash
curl -s localhost:8080/metrics | grep '^is_governor '    # 0 = candidate, 1 = governor
```

| Role | What it does |
|---|---|
| **Candidate** | Keeps full state, cannot write transactions to the chain |
| **Governor** | Runs consensus. Candidates are randomly promoted at reconfiguration (about every 2 weeks) and earn twice the gas share while governor |

## Official status dashboard (optional)

Needs the UDP status server enabled in the installer:

```bash
pip install python-dateutil requests
python status.py            # from the Redbelly support portal; connects to localhost:6540
```
