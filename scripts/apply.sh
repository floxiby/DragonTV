#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM="${1:-$ROOT/wholphin}"
PIN=c530f5c5f6092880fb21ab29b4f300a74aa66b3b
if [[ ! -d "$UPSTREAM/.git" ]]; then
  git clone --branch v1.1.2 --single-branch https://github.com/damontecres/Wholphin.git "$UPSTREAM"
fi
actual="$(git -C "$UPSTREAM" rev-parse HEAD)"
[[ "$actual" == "$PIN" ]] || { echo "Commit upstream inattendu : $actual" >&2; exit 1; }
if git -C "$UPSTREAM" apply --reverse --check "$ROOT/dragon-tv.patch" 2>/dev/null; then
  echo "Le correctif est déjà appliqué."
  exit 0
fi
[[ -z "$(git -C "$UPSTREAM" status --porcelain)" ]] || { echo "Copie upstream non propre, arrêt." >&2; exit 1; }
git -C "$UPSTREAM" apply --check "$ROOT/dragon-tv.patch"
git -C "$UPSTREAM" apply "$ROOT/dragon-tv.patch"
echo "Dragon TV alpha : correctif appliqué."
