#!/usr/bin/env bash
# From the repository root, after extracting both release artifacts into packages/.
set -euo pipefail
mkdir -p preview/web
unzip -qo packages/DragonStream-Mobile-0.2.0-PWA.zip -d package
dest=package/www/applications
mkdir -p "$dest"
cp applications/{index.html,style.css,apps.js,bouton.js,qr.js,qr-license.txt} "$dest/"
cp package/www/assets/assets/icons/dragon_stream.png "$dest/dragon.png"
cp packages/DragonStream-Mobile-0.2.0.apk "$dest/"
cp applications/dragon-stream.caddy package/
(cd "$dest" && sha256sum DragonStream-Mobile-0.2.0.apk > SHA256SUMS.txt)
cp applications/tests/header.html preview/web/index.html
ln -sfn ../package/www preview/dragon-stream
cp applications/bouton.js package/Bouton-Applications.txt
cp applications/{INSTALLATION.txt,Mettre-a-jour.ps1,Mettre-a-jour.cmd} package/
