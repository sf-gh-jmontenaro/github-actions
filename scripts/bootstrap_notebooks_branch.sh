#!/usr/bin/env bash
# One-time setup: create an orphan `notebooks` branch containing only .ipynb files.
# Usage: bootstrap_notebooks_branch.sh [branch-name]   (run inside the cloned repo)
set -euo pipefail

BRANCH="${1:-notebooks}"

git checkout --orphan "$BRANCH"
git rm -rf . >/dev/null 2>&1 || true

cat > .gitignore <<'EOF'
# Keep this branch notebooks-only: ignore everything except .ipynb files and folders.
*
!*/
!*.ipynb
!.gitignore
EOF

git add .gitignore
git commit -m "chore: initialize notebooks-only branch"
git push -u origin "$BRANCH"
echo "Created '$BRANCH'. Add .ipynb files there; point your Snowflake Git workspace at this branch."
