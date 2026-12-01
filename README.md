# Notebook -> .py mirror (GitHub Actions)

`.ipynb` files are the source of truth. On every push to the `notebooks` branch, a GitHub Action converts each notebook to a
percent-format `.py` file (via `jupytext`, outputs excluded) and commits it to `py/` on the `artifacts` branch. Those `.py`
files exist only for readable diffs and code review.

## Branches

| Branch | Contains | Used by |
|---|---|---|
| `main` | this tooling (template workflow, bootstrap script, docs) | maintainers |
| `notebooks` | `.ipynb` files + `.github/workflows/notebook-to-py.yml` | Snowflake Git workspace (read/write) |
| `artifacts` | `py/**.py` mirrors (auto-created, bot-written) | diffs, review |

```
templates/notebook-to-py.yml           # workflow source; copied onto the notebooks branch
scripts/bootstrap_notebooks_branch.sh  # one-time notebooks branch creation
```

## Why this shape

- A Snowflake Git workspace syncs a whole branch with no path filter, so the notebooks get their own branch.
- GitHub runs a workflow from the branch that was pushed, so the workflow file must live on `notebooks`. It is the only
  non-notebook file the workspace will show (under `.github/`).
- `.py` files go to `artifacts`, which the workspace never syncs. The workflow triggers only on `notebooks`, so there is no
  push loop.

## Setup

1. Create one GitHub repository (for example, `github-actions`). Either `git init` this folder and add the remote, or clone
   the repo and copy these files in, not both. Commit and push to `main`.
2. From that clone, run `bash scripts/bootstrap_notebooks_branch.sh notebooks`.
3. Repo settings -> Actions -> General -> Workflow permissions: **Read and write**. If you protect `artifacts`, allow
   `github-actions[bot]` to push.
4. In Snowsight: **Projects -> Workspaces -> From Git repository**, enter the repo URL, authenticate (OAuth/PAT), then
   switch to the `notebooks` branch (Changes tab -> branch menu -> Fetch All if it isn't listed). Git workspace creation
   is UI-only and each user creates their own.
5. Add or edit notebooks in the workspace and push (Changes -> Push). The Action updates `py/` on `artifacts`.

To change the workflow later, edit it on the `notebooks` branch (and keep `templates/` in sync).

## Notes

- Mirror paths match notebook paths: `a/b.ipynb` becomes `py/a/b.py` on `artifacts`.
- Deleted notebooks remove their `.py` (the output dir is regenerated each run).
- To diff a change: compare `artifacts` commits, or `git diff <old>..<new> -- py/`.
- `%%sql` cells are kept as commented magics in the `.py`.

---
Built with Snowflake Cortex Code.
