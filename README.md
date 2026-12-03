# Notebook -> .py mirror (GitHub Actions)

`.ipynb` files are the source of truth. On every push to `main` that changes a notebook under `notebooks/`, a GitHub
Action converts each one to a percent-format `.py` file (via `jupytext`, outputs excluded) and commits the result to
`py/` on the `artifacts` branch. The `.py` files exist only for readable diffs and code review.

## Layout

```
main
├── .github/workflows/notebook-to-py.yml   # the Action
├── notebooks/                             # source of truth (.ipynb)
│   └── hello.ipynb
└── README.md

artifacts   (auto-created by the Action, bot-written)
└── py/hello.py                            # mirrors notebooks/, same relative paths
```

Mirror paths drop the `notebooks/` prefix: `notebooks/a/b.ipynb` becomes `py/a/b.py`. Deleted notebooks remove their
`.py` (the output directory is regenerated on every run).

## Try it

1. Create your own repo from this one (**Use this template**, or copy the files into a new repo).
2. Repo Settings -> Actions -> General -> Workflow permissions: **Read and write**.
3. Push a change to any `.ipynb` in `notebooks/` (or run the workflow manually from the Actions tab).
4. When the run finishes, a new `artifacts` branch holds the `.py` mirrors. Compare changes with
   `git diff <old>..<new> -- py/` on that branch.

If you copy or fork instead of using the template, make sure Actions are enabled on the new repo.

## Editing in Snowsight

1. Projects -> Workspaces -> **From Git repository**, enter the repo URL, and authenticate (OAuth or PAT).
   Git workspace creation is UI-only, and each user creates their own.
2. Open `notebooks/hello.ipynb`, edit, and save.
3. Changes tab -> write a commit message -> **Push**. The Action runs and updates `artifacts`.

A Git workspace syncs a whole branch, with no path filter, so it will show everything on `main` (the README and
`.github/` as well as the notebooks).

Edit notebooks, not the generated `.py` files; the next run overwrites them.

---
Built with Snowflake Cortex Code.
