#!/usr/bin/env bash
# Usage: convert_notebooks.sh <notebook_root> <output_dir>
# Mirrors every .ipynb under <notebook_root> to a percent-format .py under <output_dir>,
# preserving relative paths. <output_dir> is wiped first so deleted notebooks disappear.
set -euo pipefail

SRC="${1:?notebook root required}"
OUT="${2:?output dir required}"

rm -rf "$OUT"
mkdir -p "$OUT"

count=0
while IFS= read -r -d '' nb; do
  rel="${nb#"$SRC"/}"
  dest="$OUT/${rel%.ipynb}.py"
  mkdir -p "$(dirname "$dest")"
  # py:percent keeps cell boundaries (# %%) so diffs map to notebook cells.
  # --update-metadata strips volatile kernel/version metadata; outputs are never exported.
  jupytext --to py:percent \
    --opt comment_magics=true \
    --update-metadata '{"jupytext": null}' \
    --output "$dest" "$nb" >/dev/null
  count=$((count + 1))
done < <(find "$SRC" -type f -name '*.ipynb' -not -path '*/.ipynb_checkpoints/*' -not -path '*/.git/*' -print0)

echo "Converted $count notebook(s) -> $OUT"
