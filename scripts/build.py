#!/usr/bin/env python3
"""Collect every guide repo of the owner that has the topic `vickypulsican-guide`
and lay it out for GitBook (single space in ./guides):

  guides/README.md               home page: list of all guides
  guides/SUMMARY.md              GitBook sidebar (one group per guide)
  guides/<repo>/README.md ...    the guide's own Markdown files and images

Runs in GitHub Actions (see .github/workflows/sync.yml). Never edit guides/ by hand:
it is rebuilt from the guide repos on every run.
"""
import json, os, re, shutil, subprocess, sys, tempfile, urllib.request

OWNER = os.environ.get("OWNER", "VickyPulsican")
TOPIC = os.environ.get("TOPIC", "vickypulsican-guide")
SELF = os.environ.get("SELF_REPO", "vickypulsican-guide")
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "guides")
IMG = re.compile(r"\.(png|jpe?g|gif|svg|webp)$", re.I)
LINK = re.compile(r"(!?\[[^\]]*\]\()([^)\s]+)(\))")
SAFE = re.compile(r"^[A-Za-z0-9_.-]+$")


TOPICS = {}          # repo -> its GitHub topics (to group guides by network)


def find_repos():
    """Repo names with the topic. GUIDE_REPOS (comma list) overrides, for local tests."""
    if os.environ.get("GUIDE_REPOS"):
        return [r.strip() for r in os.environ["GUIDE_REPOS"].split(",") if r.strip()]
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "guide-sync"}
    if os.environ.get("GITHUB_TOKEN"):
        headers["Authorization"] = "Bearer " + os.environ["GITHUB_TOKEN"]
    repos, page = [], 1
    while True:
        url = f"https://api.github.com/users/{OWNER}/repos?per_page=100&page={page}&type=owner"
        data = json.load(urllib.request.urlopen(urllib.request.Request(url, headers=headers)))
        if not data:
            break
        for r in data:
            if TOPIC in r.get("topics", []) and r["name"] != SELF and not r.get("private") and not r.get("archived"):
                repos.append(r["name"])
                TOPICS[r["name"]] = r.get("topics", [])
        page += 1
    return sorted(repos)


SITE_RAW = "https://raw.githubusercontent.com/VickyPulsican/vickypulsican-site/main/"


def load_site():
    """networks and chains from the website's data.json (single source of truth)"""
    try:
        return json.load(urllib.request.urlopen(SITE_RAW + "data.json", timeout=20))
    except Exception as e:
        print(f"warn: data.json not loaded: {e}", file=sys.stderr)
        return {}


def fetch(url, dest):
    try:
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with urllib.request.urlopen(url, timeout=20) as r, open(dest, "wb") as f:
            f.write(r.read())
        return True
    except Exception:
        return False


def norm(x):
    return re.sub(r"[^a-z0-9]", "", str(x).lower())


def short_name(n):
    return re.sub(r"(?i)\s+network$", "", n)


def network_of(repo, title, nets):
    """the data.json network a guide belongs to: by repo topic, else by a network name in the title"""
    topics = {norm(t) for t in TOPICS.get(repo, [])}
    for n in nets:
        if {norm(n["name"]), norm(short_name(n["name"]))} & topics:
            return n
    for n in sorted(nets, key=lambda n: len(n["name"]), reverse=True):
        if norm(short_name(n["name"])) and norm(short_name(n["name"])) in norm(title):
            return n
    return None


def slug(n):
    return re.sub(r"[^a-z0-9]+", "-", n["name"].lower()).strip("-")


SOCIAL = [("web", "Website"), ("x", "X"), ("telegram", "Telegram"), ("discord", "Discord")]


def network_page(n, chain, guides, logo_ok):
    out = []
    if logo_ok:
        out += [f'<p align="center"><img src="logos/{slug(n)}.png" width="96" alt="{n["name"]}"></p>', ""]
    out += [f"# {short_name(n['name'])}", "", f"**{n.get('role', 'Validator')}** · {n.get('type', '').capitalize()}", ""]
    rows = []
    if chain and chain.get("id"):
        rows.append(("Chain", f"`{chain['id']}`"))
    if n.get("commission") and n["commission"] not in ("-", "—"):
        rows.append(("Commission", n["commission"]))
    if n.get("stake") and n["stake"] != "none":
        rows.append(("Stake", f"[Delegate to Vicky_Pulsican]({n['stake']})"))
    links = " · ".join(f"[{label}]({n['links'][k]})" for k, label in SOCIAL if (n.get("links") or {}).get(k))
    if links:
        rows.append(("Links", links))
    if rows:
        out += ["| | |", "|---|---|"] + [f"| {a} | {b} |" for a, b in rows] + [""]
    if chain and chain.get("endpoints"):
        out += ["## Public endpoints", "", "| Service | Endpoint |", "|---|---|"]
        out += [f"| {k} | `{v}` |" for k, v in chain["endpoints"]] + [""]
    if guides:
        out += ["## Guides", ""] + [f"* [{t}](../{r}/README.md)" for r, t, _ in guides] + [""]
    out += [f"More on [vickypulsican.com](https://vickypulsican.com)", ""]
    return "\n".join(out)


def first_heading(path, fallback):
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            if line.startswith("# "):
                return re.split(r"\s+[—–|]\s+", line[2:].strip())[0]
            m = re.search(r"<h1[^>]*>(.*?)</h1>", line, re.I)   # README with an HTML title
            if m and re.sub(r"<[^>]+>", "", m.group(1)).strip():
                return re.split(r"\s+[—–|]\s+", re.sub(r"<[^>]+>", "", m.group(1)).strip())[0]
    return fallback


def fix_links(text, repo, branch):
    """Links to .md / images stay relative; links to other repo files go to GitHub."""
    def sub(m):
        url = m.group(2)
        if re.match(r"^(https?:|mailto:|#|/)", url):
            return m.group(0)
        path = url.split("#")[0]
        if path.lower().endswith(".md") or IMG.search(path):
            return m.group(0)
        return f"{m.group(1)}https://github.com/{OWNER}/{repo}/blob/{branch}/{url}{m.group(3)}"
    return LINK.sub(sub, text)


def build_one(repo, tmp, dest):
    src = os.path.join(tmp, repo)
    subprocess.run(["git", "clone", "-q", "--depth", "1", f"https://github.com/{OWNER}/{repo}.git", src], check=True)
    branch = subprocess.run(["git", "-C", src, "rev-parse", "--abbrev-ref", "HEAD"],
                            check=True, capture_output=True, text=True).stdout.strip()
    pages = []
    for root, dirs, files in os.walk(src):
        dirs[:] = [d for d in dirs if not d.startswith(".")]
        for name in files:
            rel = os.path.relpath(os.path.join(root, name), src)
            if name.lower() == "summary.md":
                continue
            if name.lower().endswith(".md"):
                if os.sep in rel:          # only top-level Markdown pages
                    continue
                target = os.path.join(dest, rel)
                os.makedirs(os.path.dirname(target), exist_ok=True)
                with open(os.path.join(root, name), encoding="utf-8", errors="replace") as f:
                    text = f.read()
                with open(target, "w", encoding="utf-8") as f:
                    f.write(fix_links(text, repo, branch))
                pages.append(rel)
            elif IMG.search(name):
                target = os.path.join(dest, rel)
                os.makedirs(os.path.dirname(target), exist_ok=True)
                shutil.copy2(os.path.join(root, name), target)
    if "README.md" not in pages:
        raise RuntimeError("no README.md")
    pages.sort(key=lambda p: (p != "README.md", p.lower()))
    return [(p, "Overview" if p == "README.md" else first_heading(os.path.join(dest, p), p[:-3]))
            for p in pages], first_heading(os.path.join(dest, "README.md"), repo)


def main():
    repos = [r for r in find_repos() if SAFE.match(r)]
    if not repos:                                    # safety: never wipe the site
        print(f"No repo has the topic '{TOPIC}' - nothing changed.")
        return
    tmp = tempfile.mkdtemp()
    new = OUT + ".new"
    shutil.rmtree(new, ignore_errors=True)
    os.makedirs(new)
    built = []
    for repo in repos:
        try:
            pages, title = build_one(repo, tmp, os.path.join(new, repo))
            built.append((repo, title, pages))
            print(f"ok   {repo}: {len(pages)} pages")
        except Exception as e:                       # one broken guide never blocks the rest
            shutil.rmtree(os.path.join(new, repo), ignore_errors=True)
            old = os.path.join(OUT, repo)
            if os.path.isdir(old):                   # keep the last good copy
                shutil.copytree(old, os.path.join(new, repo))
                pages = [(p, "Overview" if p == "README.md" else first_heading(os.path.join(old, p), p))
                         for p in sorted(os.listdir(old), key=lambda p: (p != "README.md", p)) if p.endswith(".md")]
                built.append((repo, first_heading(os.path.join(old, "README.md"), repo), pages))
            print(f"FAIL {repo}: {e}", file=sys.stderr)
    built.sort(key=lambda b: b[1].lower())

    site = load_site()
    nets = site.get("networks", [])
    chains = {c.get("name"): c for c in (site.get("chains") or {}).values()} if isinstance(site.get("chains"), dict) else {}
    by_net, other = {}, []
    for repo, title, pages in built:
        n = network_of(repo, title, nets)
        (by_net.setdefault(n["name"], []) if n else other).append((repo, title, pages))
    for g in by_net.values():          # multi-page guides first, then by title
        g.sort(key=lambda b: (len(b[2]) == 1, b[1].lower()))

    # network pages (one per data.json network, guides nested under it)
    groups = {"mainnet": [], "testnet": []}
    for n in sorted(nets, key=lambda n: n["name"].lower()):
        logo_ok = bool(n.get("logo")) and fetch(SITE_RAW + n["logo"], os.path.join(new, "networks", "logos", slug(n) + ".png"))
        os.makedirs(os.path.join(new, "networks"), exist_ok=True)
        with open(os.path.join(new, "networks", slug(n) + ".md"), "w") as f:
            f.write(network_page(n, chains.get(n["name"]), by_net.get(n["name"], []), logo_ok))
        groups.setdefault(str(n.get("type", "mainnet")).lower(), []).append(n)

    # home page from the editable template
    fetch(SITE_RAW + "avatar.png", os.path.join(new, "images", "avatar.png"))
    lines = []
    for typ in ("mainnet", "testnet"):
        if groups.get(typ):
            lines += [f"**{typ.capitalize()}**", ""]
            for n in groups[typ]:
                stake = f" · [Stake]({n['stake']})" if n.get("stake") and n["stake"] != "none" else ""
                lines.append(f"* [{short_name(n['name'])}](networks/{slug(n)}.md) · {n.get('role', '')}{stake}")
            lines.append("")
    tpl_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "templates", "home.md")
    tpl = open(tpl_path).read() if os.path.exists(tpl_path) else "# Node Guides\n\n{{NETWORKS}}\n"
    with open(os.path.join(new, "README.md"), "w") as f:
        f.write(tpl.replace("{{NETWORKS}}", "\n".join(lines).strip()))

    # sidebar like UTSA: MAINNET / TESTNET groups, one folder per network, guides and steps nested
    summary = ["# Table of contents", "", "* [Vicky_Pulsican](README.md)", ""]
    def guide_lines(repo, title, pages, ind):
        out = [f"{ind}* [{title}]({repo}/README.md)"]
        out += [f"{ind}  * [{t}]({repo}/{p})" for p, t in pages if p != "README.md"]
        return out
    for typ in ("mainnet", "testnet"):
        if not groups.get(typ):
            continue
        summary += [f"## {typ.capitalize()}", ""]
        for n in groups[typ]:
            summary.append(f"* [{short_name(n['name'])}](networks/{slug(n)}.md)")
            for repo, title, pages in by_net.get(n["name"], []):
                summary += guide_lines(repo, title, pages, "  ")
        summary.append("")
    if other:
        summary += ["## Other guides", ""]
        for repo, title, pages in sorted(other, key=lambda b: b[1].lower()):
            summary += guide_lines(repo, title, pages, "")
        summary.append("")
    with open(os.path.join(new, "SUMMARY.md"), "w") as f:
        f.write("\n".join(summary))

    # keep GitBook's own files (uploaded assets) if it created any
    if os.path.isdir(os.path.join(OUT, ".gitbook")):
        shutil.copytree(os.path.join(OUT, ".gitbook"), os.path.join(new, ".gitbook"))
    shutil.rmtree(OUT, ignore_errors=True)
    os.rename(new, OUT)
    shutil.rmtree(tmp, ignore_errors=True)
    print(f"{len(built)} guide(s) built")


if __name__ == "__main__":
    main()
