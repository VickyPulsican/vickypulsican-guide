# 4. State sync and run

State sync (recommended by the Worrell guide) fetches a verified recent state instead of replaying every block, so the node is at the chain head in minutes and runs `v0.2.1` from the start.

> Only if the chain is still **below height 534400** (before the upgrade of 11 December 2026): install `v0.2.0` instead and follow [step 7](07-updates.md) for the switch. Check the height first: `curl -s https://worrell-rpc-t2.crptcpchk.com/status | jq -r .result.sync_info.latest_block_height`

```bash
sudo systemctl stop worrelld 2>/dev/null
cp $HOME/.worrell/data/priv_validator_state.json $HOME/.worrell/priv_validator_state.json.backup
worrelld comet unsafe-reset-all --home $HOME/.worrell --keep-addr-book

SNAP_RPC="https://worrell-rpc-t2.crptcpchk.com"
CHECK_RPC="https://worrell-testnet2-rpc.bonynode.online"
LATEST=$(curl -s $SNAP_RPC/block | jq -r .result.block.header.height)
TRUST_HEIGHT=$((LATEST - 2000))
TRUST_HASH=$(curl -s "$SNAP_RPC/block?height=$TRUST_HEIGHT" | jq -r .result.block_id.hash)
# the second, independent RPC must return the same hash
[ "$TRUST_HASH" = "$(curl -s "$CHECK_RPC/block?height=$TRUST_HEIGHT" | jq -r .result.block_id.hash)" ] && echo "trust hash OK: $TRUST_HEIGHT $TRUST_HASH"

sed -i -E "s|^(enable[[:space:]]+=[[:space:]]+).*$|\1true| ; \
s|^(rpc_servers[[:space:]]+=[[:space:]]+).*$|\1\"$SNAP_RPC,$CHECK_RPC\"| ; \
s|^(trust_height[[:space:]]+=[[:space:]]+).*$|\1$TRUST_HEIGHT| ; \
s|^(trust_hash[[:space:]]+=[[:space:]]+).*$|\1\"$TRUST_HASH\"|" $HOME/.worrell/config/config.toml

mv $HOME/.worrell/priv_validator_state.json.backup $HOME/.worrell/data/priv_validator_state.json
sudo systemctl start worrelld && journalctl -u worrelld -f -o cat
```

Only continue if the script printed `trust hash OK`. Other public RPCs are listed in the [network guide](https://github.com/worrellchain/networks/tree/main/worrell-testnet-2).

```bash
curl -s localhost:26657/status | jq -r '.result.sync_info | "height=\(.latest_block_height) catching_up=\(.catching_up)"'
```

When `catching_up` is `false`, switch state sync off again so a later restart does not try it: `sed -i -E 's|^(enable[[:space:]]+=[[:space:]]+).*$|\1false|' $HOME/.worrell/config/config.toml` (the change applies at the next restart).
