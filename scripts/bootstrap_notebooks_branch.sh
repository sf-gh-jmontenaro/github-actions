#!/usr/bin/env bash
# One-time setup, run from a clone of the repo on `main`.
# Creates an orphan `notebooks` branch holding only .ipynb files plus the workflow
# (copied from templates/notebook-to-py.yml). Usage: bootstrap_notebooks_branch.sh [branch]
set -euo pipefail

BRANCH="${1:-notebooks}"
TEMPLATE="$(mktemp)"
cp templates/notebook-to-py.yml "$TEMPLATE"

git checkout --orphan "$BRANCH"
git rm -rf . >/dev/null 2>&1 || true

mkdir -p .github/workflows
cp "$TEMPLATE" .github/workflows/notebook-to-py.yml

cat > .gitignore <<'EOF'
# Notebooks-only branch: ignore everything except .ipynb files, folders, and the workflow.
*
!*/
!*.ipynb
!.gitignore
!.github/
!.github/workflows/
!.github/workflows/notebook-to-py.yml
EOF

git add .gitignore .github
git commit -m "chore: initialize notebooks-only branch with mirror workflow"
git push -u origin "$BRANCH"
git checkout main
echo "Created '$BRANCH'. Point your Snowflake Git workspace at it. The 'artifacts' branch is created on first run."
