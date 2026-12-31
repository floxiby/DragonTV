#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM="${1:-$ROOT/wholphin}"
PIN=c530f5c5f6092880fb21ab29b4f300a74aa66b3b
ASSETS="$ROOT/branding/android-res"
MANIFEST="$ROOT/branding/android-res.sha256"

# The approved raster resources are kept as ordinary Git assets, not large base85 patch hunks.
# Validate both allowed relative paths and all hashes before touching the checkout.
while read -r digest rel; do
  [[ "$digest" =~ ^[0-9a-f]{64}$ && "$rel" =~ ^\./(drawable-(nodpi|xhdpi|xxxhdpi)|mipmap-(mdpi|hdpi|xhdpi|xxhdpi|xxxhdpi))/dragon_stream_[a-z_]+\.(png|webp)$ ]] ||
    { echo "Ressource de marque invalide : $rel" >&2; exit 1; }
done < "$MANIFEST"
(cd "$ASSETS"; sha256sum --strict -c "$MANIFEST")

install_branding() {
  while read -r digest rel; do
    rel="${rel#./}"
    target="$UPSTREAM/app/src/main/res/$rel"
    if [[ -e "$target" ]]; then
      cmp -s "$ASSETS/$rel" "$target" ||
        { echo "Ressource existante différente : $target" >&2; return 1; }
    else
      install -D -m 0644 "$ASSETS/$rel" "$target"
    fi
  done < "$MANIFEST"
}

if [[ ! -d "$UPSTREAM/.git" ]]; then
  git clone --branch v1.1.2 --single-branch https://github.com/damontecres/Wholphin.git "$UPSTREAM"
fi
actual="$(git -C "$UPSTREAM" rev-parse HEAD)"
[[ "$actual" == "$PIN" ]] || { echo "Commit upstream inattendu : $actual" >&2; exit 1; }
if git -C "$UPSTREAM" apply --reverse --check "$ROOT/dragon-tv.patch" 2>/dev/null; then
  install_branding
  echo "Le correctif Dragon Stream est déjà appliqué."
  exit 0
fi
[[ -z "$(git -C "$UPSTREAM" status --porcelain)" ]] || { echo "Copie upstream non propre, arrêt." >&2; exit 1; }
git -C "$UPSTREAM" apply --check "$ROOT/dragon-tv.patch"
git -C "$UPSTREAM" apply "$ROOT/dragon-tv.patch"
install_branding
echo "Dragon Stream alpha : correctif et ressources appliqués."
