# Vicky_Pulsican Docs

Source of the GitBook site with all node and validator guides by **Vicky_Pulsican**.

## How it works

1. Every guide lives in its own repo (for example `genlayer-clarke-validator`).
2. Give that repo the topic **`vickypulsican-guide`** (repo page → About → ⚙️ → Topics).
3. Every 30 minutes a GitHub Action copies all such guides into `guides/` and rebuilds the sidebar.
   For an instant sync: **Actions → Sync guides → Run workflow**.
4. GitBook syncs `guides/` automatically.

**Edit guides only in their own repos.** `guides/` is rebuilt on every run, so edits here or in the
GitBook editor are overwritten.
