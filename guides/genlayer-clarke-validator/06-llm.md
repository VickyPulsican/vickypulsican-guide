# 6. LLM providers

Every validator needs an LLM. Without a working provider the node runs **degraded** and votes **Timeout** on every LLM transaction (which can be penalized).

Setup used here:

| Priority | Provider | Model | Source |
|---|---|---|---|
| 10 (first) | Pearl | `deepseek-ai/DeepSeek-V4.1-Flash-1017` | GenLayer team |
| 5 (fallback) | Google | `gemini-3.1-flash-lite` | Own free key |

LLM config file: `opt/genvm/current/config/genvm-module-llm.yaml`.
The default Lua router sorts providers by `meta.priority` (higher first).

## 1. age key (to receive the team key)

```bash
apt install -y age
age-keygen -o /root/genlayer-age.key
chmod 600 /root/genlayer-age.key
grep "public key" /root/genlayer-age.key
```

Send only the `age1...` public key to Deckard and ask for an LLM key. Back up `/root/genlayer-age.key`.

## 2. Decrypt the Pearl key into the env file

Paste the armored block from Telegram into a file, then write the key straight to the env file (it never appears on screen):

```bash
nano /root/pearl.age      # paste -----BEGIN AGE ENCRYPTED FILE----- ... END
KEY=$(age -d -i /root/genlayer-age.key /root/pearl.age | tr -d '\r\n') && \
  echo "PEARLKEY=$KEY" >> /etc/genlayer.env && unset KEY
grep -c '^PEARLKEY=' /etc/genlayer.env    # 1
rm /root/pearl.age
```

## 3. Add the Pearl backend

Host **without** `/v1` — the node adds it.

```bash
cd /opt/genlayer/v0.6.1
F=opt/genvm/current/config/genvm-module-llm.yaml
cp $F $F.orig
python3 - <<'EOF'
p="opt/genvm/current/config/genvm-module-llm.yaml"
s=open(p).read()
block='''  pearl:
    host: https://inference.pearlresearch.ai
    provider: openai-compatible
    key: ${ENV[PEARLKEY]}
    models:
      "deepseek-ai/DeepSeek-V4.1-Flash-1017":
        supports_json: true
    meta:
      priority: 10

'''
assert "\n  google:\n" in s
s=s.replace("\n  google:\n","\n"+block+"  google:\n",1)
open(p,"w").write(s)
print("pearl added")
EOF
```

## 4. Gemini fallback (optional, free)

1. Create a key at <https://aistudio.google.com/apikey>.
2. Add to `/etc/genlayer.env`: `GEMINIKEY=<key>`
3. `gemini-2.5-flash` returns **404 for new users** — switch the model and set its priority:

```bash
sed -i 's|^      gemini-2.5-flash:|      gemini-3.1-flash-lite:|' $F
python3 - <<'EOF'
p="opt/genvm/current/config/genvm-module-llm.yaml"
s=open(p).read()
if "\n  atoma:" in s and "priority: 5" not in s:
    s=s.replace("\n  atoma:","    meta:\n      priority: 5\n\n  atoma:",1)
open(p,"w").write(s)
EOF
sed -n '/^  pearl:/,/^  atoma:/p' $F
```

Test which Gemini models answer your key (look for `200`):

```bash
set -a; . /etc/genlayer.env; set +a
for m in gemini-3.1-flash-lite gemini-3-flash-preview; do
  echo -n "$m -> "
  curl -s --max-time 40 -o /dev/null -w "%{http_code}\n" -X POST -H "Content-Type: application/json" \
    "https://generativelanguage.googleapis.com/v1beta/models/${m}:generateContent?key=${GEMINIKEY}" \
    -d '{"contents":[{"parts":[{"text":"Say hi"}]}]}' || echo timeout
done
```

## 5. Apply + check

```bash
systemctl restart genlayer
sleep 60
set -a; . /etc/genlayer.env; set +a
./bin/genlayernode doctor -c $(pwd)/configs/node/config.yaml 2>&1 | grep -A6 "LLM Providers"
curl -s localhost:9153/health | grep -o '"genvm.llm":{[^}]*}'
```

Expected: `pearl: reachable, model responded`, `google: reachable, model responded`, `genvm.llm` → `healthy`.

> Changing only the YAML? Reload without restarting:
> `curl -X POST http://127.0.0.1:3999/module/restart -H 'Content-Type: application/json' -d '{"module_type":"Llm","config":null}'`
> Changing keys in the env file needs `systemctl restart genlayer`.

Next: [Monitoring →](07-monitoring.md)
