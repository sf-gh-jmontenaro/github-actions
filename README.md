# Notebook -> .py mirror (GitHub Actions)

`.ipynb` files are the source of truth. On every push to the `notebooks` branch, a GitHub Action converts each notebook to a
percent-format `.py` file (via `jupytext`, outputs excluded) and commits the result to `artifacts/py/` on `main`. Those `.py`
files exist only for readable diffs and code review.

## Layout

| Branch | Contains | Used by |
|---|---|---|
| `notebooks` | `.ipynb` only (orphan branch) | Snowflake Git workspace (read/write) |
| `main` | this tooling + `artifacts/py/**.py` | Diffs, review, CI |

```
.github/workflows/notebook-to-py.yml   # trigger: push to notebooks
scripts/convert_notebooks.sh           # ipynb -> py (path-preserving, wipes stale outputs)
scripts/bootstrap_notebooks_branch.sh  # one-time orphan branch creation
```

## Why two branches

A Snowflake Git workspace syncs an entire branch; there is no path or sparse filter. The only way to expose just the
notebooks is a branch that contains just the notebooks. The workflow reads from `notebooks` and writes `.py` files to
`main`, so the workspace never sees them and there is no push loop (the workflow only triggers on `notebooks`).

## Setup

1. Create one GitHub repository for this project (for example, `github-actions`). Clone it into this folder, or initialize this folder and add the GitHub remote; do not do both.
2. Put these files at the root of the repository on `main`, then commit and push them.
3. From that clone, run `bash scripts/bootstrap_notebooks_branch.sh notebooks` (creates and pushes the notebooks-only branch).
3. Repo settings -> Actions -> General -> Workflow permissions: **Read and write**. If `main` is protected, allow
   `github-actions[bot]` to bypass, or change `TARGET_BRANCH` to a non-protected `artifacts` branch.
4. In Snowsight: **Projects -> Workspaces -> From Git repository**, enter the repo URL, authenticate (OAuth/PAT), then
   switch the workspace to the `notebooks` branch (Changes tab -> branch menu -> Fetch All if it isn't listed).
   Git workspace creation is UI-only and each user creates their own.
5. Commit/push notebooks from the workspace (Changes -> Push). The Action runs and updates `artifacts/py/` on `main`.

## Notes

- Mirror paths match notebook paths: `notebooks/a/b.ipynb` becomes `artifacts/py/a/b.py`.
- Deleted notebooks remove their `.py` (the artifact dir is regenerated each run).
- Change `SOURCE_BRANCH`, `TARGET_BRANCH`, `ARTIFACT_DIR` in the workflow `env` block to taste.
- Snowflake `%%sql` cells are preserved as commented magics in the `.py`.

---
Built with Snowflake Cortex Code.
