# 7. Updates

Atlas upgrades are announced in the Discord. The repository has no on-chain upgrade handlers yet, so an upgrade means: the team gives a **commit or tag** and a **height or time**, and every validator swaps the binary then.

```bash
cd $HOME/atlas && git fetch --all --tags
git checkout <tag-or-commit>
make build                              # new binary in ./build/atlasd
./build/atlasd version

# at the announced height / time:
sudo systemctl stop atlasd
cp ./build/atlasd $(which atlasd)
sudo systemctl start atlasd && journalctl -u atlasd -f -o cat
```

Do not run a newer `main` commit before the team asks: it can change the state machine and stop your node with an AppHash error. With a 100-block window, keep the stop → start gap under a minute.
