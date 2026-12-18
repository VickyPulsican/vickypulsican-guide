# Vicky_Pulsican Docs

All node and validator guides by **Vicky_Pulsican**, published on [GitBook](https://vicky-pulsican.gitbook.io/vicky_pulsican-docs/) and on [vickypulsican.com/guide.html](https://vickypulsican.com/guide.html). Block explorer: [explorer.vickypulsican.com](https://explorer.vickypulsican.com).

## Where things live

```
guides/
├── mainnet/
│   └── genesisl1/
│       ├── README.md            network page (info block is automatic, your text below it)
│       ├── validator/           a guide: README.md + 01-....md, 02-....md + images
│       └── monitor-bot/         copied from its code repo (see sources.json), edit there
└── testnet/
    └── genlayer/
        └── clarke-validator/
```

## Add a new guide

1. Create a folder in the network folder, e.g. `guides/mainnet/luxa/validator/`.
2. Add `README.md` (first line `# Title`) and the steps `01-requirements.md`, `02-install.md`, ...
3. Commit. Within a few minutes it is on GitBook and on the website.

You can also write in the **GitBook editor**: it saves straight into this repo.

## What is automatic

| File / folder | Comes from |
|---|---|
| `guides/README.md` (home) | `templates/home.md` + the networks in the website `data.json`. Edit the template, not the README |
| `guides/SUMMARY.md` (sidebar) | The folders. Order you set (in GitBook or here) is kept; new pages go to the end |
| The block between `<!-- auto:start -->` and `<!-- auto:end -->` in each network page | Website `data.json` (stake, commission, links, endpoints, guide list) |
| Folders listed in `sources.json` | Their code repos (monitor bot, API watchtower, ...) |
| A folder for every network in `data.json` | Created automatically when a network is added to the website |

The sync runs on every change here, twice an hour, and on demand: **Actions → Sync guides → Run workflow**.
