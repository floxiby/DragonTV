#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${1:?Indiquer le répertoire Moonfin vierge}"
REV=d0eb05edd1cef0602fbb4483dc924f878547f00c
if [[ $(git rev-parse HEAD) != "$REV" ]]; then
  echo "Moonfin Core 3.2.0 requis à la révision $REV" >&2
  exit 1
fi
git apply --check "$ROOT/mobile/dragon.patch"
git apply "$ROOT/mobile/dragon.patch"
git apply --check "$ROOT/mobile/profiles.patch"
git apply "$ROOT/mobile/profiles.patch"
git apply --check "$ROOT/mobile/common.patch"
git apply "$ROOT/mobile/common.patch"
git apply --check "$ROOT/mobile/release.patch"
git apply "$ROOT/mobile/release.patch"
python3 "$ROOT/mobile/labels.py"
bash "$ROOT/mobile/resources.sh"
cat > DRAGON-STREAM.md <<EOF
Dragon Stream Mobile 0.2.0 (2 janvier 2027), dérivé de Moonfin Core 3.2.0.
https://github.com/Moonfin-Client/Moonfin-Core/commit/$REV
Adaptations sous GPL v3 ou ultérieure, voir LICENSE.
Identité, lancement, connexion Jellyfin directe, mises à jour et notifications,
identifiants Android et iOS, icônes et configuration de la version Web.
EOF
