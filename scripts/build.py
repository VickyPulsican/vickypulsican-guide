#!/usr/bin/env python3
"""Keep the GitBook content in guides/ up to date (UTSA-style single repo).

Layout (you write here, on GitHub or in the GitBook editor):

  guides/README.md                         home page   (generated from templates/home.md)
  guides/SUMMARY.md                        sidebar     (generated from the folders, existing order kept)
  guides/mainnet/<network>/README.md       network page: text is yours, the block between
                                           <!-- auto:start --> and <!-- auto:end --> comes from data.json
  guides/mainnet/<network>/<guide>/        a guide: README.md + 01-....md pages + images
  guides/testnet/...                       same for testnets
  guides/archive/<network>/...             networks with "status": "archived" in data.json (moved here automatically)
  guides/<anything-else>/                  extra sections (e.g. wiki/) shown as their own sidebar group

Code repos listed in sources.json (monitor bot, watchtower, ...) are copied into their network folder
on every run: edit those in their own repo, not here.

Nothing you write by hand is deleted: this script only rewrites README.md (home), SUMMARY.md,
the auto blocks and the folders of sources.json.
"""
import json, os, re, shutil, subprocess, sys, tempfile, urllib.request

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
OUT = os.path.join(ROOT, "guides")
OWNER = "VickyPulsican"
SITE_RAW = "https://raw.githubusercontent.com/VickyPulsican/vickypulsican-site/main/"
IMG = re.compile(r"\.(png|jpe?g|gif|svg|webp)$", re.I)
LINK = re.compile(r"(!?\[[^\]]*\]\()([^)\s]+)(\))")
AUTO = re.compile(r"<!-- auto:start -->.*?<!-- auto:end -->", re.S)
TYPES = ("mainnet", "testnet")
ARCHIVE = "archive"           # networks with "status": "archived" in data.json live in guides/archive/<network>/


def place(n):
    return ARCHIVE if n.get("status") == "archived" else n.get("type", "mainnet")
SOCIAL = [("web", "Website"), ("x", "X"), ("telegram", "Telegram"), ("discord", "Discord")]


# ---------- helpers ----------
def fetch(url, dest=None, timeout=20):
    with urllib.request.urlopen(url, timeout=timeout) as r:
        data = r.read()
    if dest:
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "wb") as f:
            f.write(data)
    return data


def norm(x):
    return re.sub(r"[^a-z0-9]", "", str(x).lower())


def short_name(name):
    return re.sub(r"(?i)\s+network$", "", name)


def slug(name):
    return re.sub(r"[^a-z0-9]+", "-", short_name(name).lower()).strip("-")


def first_heading(path, fallback):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                if line.startswith("# "):
                    return re.split(r"\s+[—–|]\s+", line[2:].strip())[0]
                m = re.search(r"<h1[^>]*>(.*?)</h1>", line, re.I)
                if m and re.sub(r"<[^>]+>", "", m.group(1)).strip():
                    return re.split(r"\s+[—–|]\s+", re.sub(r"<[^>]+>", "", m.group(1)).strip())[0]
    except OSError:
        pass
    return fallback


def rel(path):
    return os.path.relpath(path, OUT).replace(os.sep, "/")


# ---------- network pages ----------
def auto_block(n, chain, guides):
    rows = []
    if chain and chain.get("id"):
        rows.append(("Chain", f"`{chain['id']}`"))
    if n.get("status") == "archived":
        rows.append(("Status", f"Archived · node stopped{' ' + n['ended'] if n.get('ended') else ''}"))
    if n.get("role"):
        rows.append(("Role", n["role"]))
    if n.get("commission") and n["commission"] not in ("-", "—"):
        rows.append(("Commission", n["commission"]))
    if n.get("stake") and n["stake"] != "none" and n.get("status") != "archived":
        rows.append(("Stake", f"[Delegate to Vicky_Pulsican]({n['stake']})"))
    links = " · ".join(f"[{label}]({n['links'][k]})" for k, label in SOCIAL if (n.get("links") or {}).get(k))
    if links:
        rows.append(("Links", links))
    out = ["<!-- auto:start -->", "<!-- this block is updated automatically from the website data; write your own text below it -->", ""]
    if rows:
        out += ["| | |", "|---|---|"] + [f"| {a} | {b} |" for a, b in rows] + [""]
    if chain and chain.get("endpoints"):
        out += ["## Public endpoints", "", "| Service | Endpoint |", "|---|---|"]
        out += [f"| {k} | `{v}` |" for k, v in chain["endpoints"]] + [""]
    if guides:
        out += ["## Guides", ""] + [f"* [{t}]({p})" for p, t in guides] + [""]
    out += ["<!-- auto:end -->"]
    return "\n".join(out)


def update_network(n, chain, typ, order):
    d = os.path.join(OUT, typ, slug(n["name"]))
    # a network that moved (testnet -> mainnet, or into the archive) takes its folder with it
    for other in TYPES + (ARCHIVE,):
        old = os.path.join(OUT, other, slug(n["name"]))
        if other != typ and os.path.isdir(old) and not os.path.isdir(d):
            os.makedirs(os.path.dirname(d), exist_ok=True)
            shutil.move(old, d)
    os.makedirs(d, exist_ok=True)
    if n.get("logo"):
        try:
            fetch(SITE_RAW + n["logo"], os.path.join(d, "logo.png"))
        except Exception as e:
            print(f"warn: logo {n['name']}: {e}", file=sys.stderr)
    guides = [(f"{g}/README.md", first_heading(os.path.join(d, g, "README.md"), g))
              for g in os.listdir(d) if os.path.isfile(os.path.join(d, g, "README.md"))]
    guides.sort(key=lambda x: (order.get(rel(os.path.join(d, x[0])), 10**6), x[0]))
    block = auto_block(n, chain, guides)
    readme = os.path.join(d, "README.md")
    if os.path.exists(readme):
        s = open(readme, encoding="utf-8").read()
        s = AUTO.sub(lambda m: block, s) if AUTO.search(s) else s.rstrip() + "\n\n" + block + "\n"
        if 'src="logo.png"' not in s and os.path.exists(os.path.join(d, "logo.png")):  # logo added after the page was made
            s = '<p align="center"><img src="logo.png" width="96" alt=""></p>\n\n' + s
    else:
        logo = '<p align="center"><img src="logo.png" width="96" alt=""></p>\n\n' if os.path.exists(os.path.join(d, "logo.png")) else ""
        s = f"{logo}# {short_name(n['name'])}\n\n{block}\n"
    open(readme, "w", encoding="utf-8").write(s)


# ---------- code repos (sources.json) ----------
def sync_source(repo, dest, tmp):
    src = os.path.join(tmp, repo)
    subprocess.run(["git", "clone", "-q", "--depth", "1", f"https://github.com/{OWNER}/{repo}.git", src], check=True)
    branch = subprocess.run(["git", "-C", src, "rev-parse", "--abbrev-ref", "HEAD"], check=True,
                            capture_output=True, text=True).stdout.strip()
    if not os.path.exists(os.path.join(src, "README.md")):
        raise RuntimeError("no README.md")
    shutil.rmtree(dest, ignore_errors=True)
    os.makedirs(dest)

    def fix(m):
        u = m.group(2)
        if re.match(r"^(https?:|mailto:|#|/)", u):
            return m.group(0)
        p = u.split("#")[0]
        if IMG.search(p) or p.lower().replace("%20", " ") in pages:
            return m.group(0)
        return f"{m.group(1)}https://github.com/{OWNER}/{repo}/blob/{branch}/{u}{m.group(3)}"

    pages = {f.lower() for f in os.listdir(src) if f.lower().endswith(".md") and f.lower() != "summary.md"}
    for root, dirs, files in os.walk(src):
        dirs[:] = [x for x in dirs if not x.startswith(".")]
        for f in files:
            r = os.path.relpath(os.path.join(root, f), src)
            if f.lower().endswith(".md") and os.sep not in r and f.lower() != "summary.md":
                text = open(os.path.join(root, f), encoding="utf-8", errors="replace").read()
                if f == "README.md":
                    note = f"> Synced from the [{repo}](https://github.com/{OWNER}/{repo}) repository. Edit it there.\n\n"
                    text = note + text
                open(os.path.join(dest, f), "w", encoding="utf-8").write(LINK.sub(fix, text))
            elif IMG.search(f):
                os.makedirs(os.path.dirname(os.path.join(dest, r)), exist_ok=True)
                shutil.copy2(os.path.join(root, f), os.path.join(dest, r))


# ---------- sidebar ----------
def old_order():
    """position of every page in the current SUMMARY.md, so a manual order (e.g. from the GitBook editor) is kept"""
    order = {}
    try:
        for i, m in enumerate(re.finditer(r"\]\(([^)]+)\)", open(os.path.join(OUT, "SUMMARY.md"), encoding="utf-8").read())):
            order.setdefault(m.group(1), i)
    except OSError:
        pass
    return order


def tree(d, order, ind):
    """sidebar lines for the pages and sub-guides inside folder d (its README is the parent)"""
    items = []
    for name in os.listdir(d):
        p = os.path.join(d, name)
        if name.startswith(".") or name in ("logo.png",):
            continue
        if os.path.isfile(p) and name.lower().endswith(".md") and name not in ("README.md", "SUMMARY.md"):
            items.append((rel(p), first_heading(p, name[:-3]), None))
        elif os.path.isdir(p) and os.path.isfile(os.path.join(p, "README.md")):
            items.append((rel(os.path.join(p, "README.md")), first_heading(os.path.join(p, "README.md"), name), p))
    items.sort(key=lambda x: (order.get(x[0], 10**6), x[0].lower()))
    out = []
    for path, title, sub in items:
        out.append(f"{ind}* [{title}]({path})")
        if sub:
            out += tree(sub, order, ind + "  ")
    return out


def main():
    site = json.loads(fetch(SITE_RAW + "data.json"))
    nets = site.get("networks", [])
    chains = {c.get("name"): c for c in (site.get("chains") or {}).values()} if isinstance(site.get("chains"), dict) else {}
    os.makedirs(OUT, exist_ok=True)

    # 1. code repos into their network folders
    sources = json.load(open(os.path.join(ROOT, "sources.json")))
    tmp = tempfile.mkdtemp()
    by_name = {short_name(n["name"]).lower(): n for n in nets}
    for net_name, repos in sources.items():
        n = by_name.get(short_name(net_name).lower())
        if not n:
            print(f"warn: {net_name} not in data.json", file=sys.stderr)
            continue
        for folder, repo in repos.items():
            try:
                sync_source(repo, os.path.join(OUT, place(n), slug(n["name"]), folder), tmp)
                print(f"ok   {repo} -> {place(n)}/{slug(n['name'])}/{folder}")
            except Exception as e:                    # keep the last good copy
                print(f"FAIL {repo}: {e}", file=sys.stderr)
    shutil.rmtree(tmp, ignore_errors=True)

    # 2. network pages
    order = old_order()
    for n in nets:
        update_network(n, chains.get(n["name"]), place(n), order)

    # 3. home page
    lines = []
    for typ in TYPES + (ARCHIVE,):
        group = sorted((n for n in nets if place(n) == typ), key=lambda n: n["name"].lower())
        if group:
            lines += [f"**{typ.capitalize()}**" + (" (stopped, kept for reference)" if typ == ARCHIVE else ""), ""]
            for n in group:
                stake = f" · [Stake]({n['stake']})" if n.get("stake") and n["stake"] != "none" and typ != ARCHIVE else ""
                lines.append(f"* [{short_name(n['name'])}]({typ}/{slug(n['name'])}/README.md) · {n.get('role', '')}{stake}")
            lines.append("")
    tpl = open(os.path.join(ROOT, "templates", "home.md"), encoding="utf-8").read()
    try:
        fetch(SITE_RAW + "avatar.png", os.path.join(OUT, "images", "avatar.png"))
    except Exception:
        pass
    open(os.path.join(OUT, "README.md"), "w", encoding="utf-8").write(tpl.replace("{{NETWORKS}}", "\n".join(lines).strip()))

    # 4. sidebar: Mainnet / Testnet / other top-level folders
    summary = ["# Table of contents", "", "* [Vicky_Pulsican](README.md)", ""]
    tops = [t for t in TYPES if os.path.isdir(os.path.join(OUT, t))]
    tops += sorted(x for x in os.listdir(OUT) if os.path.isdir(os.path.join(OUT, x)) and x not in TYPES + (ARCHIVE, "images") and not x.startswith("."))
    if os.path.isdir(os.path.join(OUT, ARCHIVE)):
        tops.append(ARCHIVE)                     # archive always last
    for top in tops:
        body = tree(os.path.join(OUT, top), order, "")
        if body:
            summary += [f"## {top.replace('-', ' ').capitalize()}", ""] + body + [""]
    open(os.path.join(OUT, "SUMMARY.md"), "w", encoding="utf-8").write("\n".join(summary))
    print("done")


if __name__ == "__main__":
    main()
