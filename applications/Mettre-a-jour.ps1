# Windows PowerShell 5.1+ ; run from the extracted archive outside the active site.
param([string]$Racine = 'C:\DragonStream')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$Source = Join-Path $PSScriptRoot 'www'
$Site = Join-Path $Racine 'www'
$Stage = Join-Path $Racine ('nouveau-' + [Guid]::NewGuid().ToString('N'))
$Sauvegarde = Join-Path $Racine ('sauvegarde-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
if (-not (Test-Path -LiteralPath (Join-Path $Site 'index.html') -PathType Leaf)) {
    throw "Installation absente dans $Site. Voir INSTALLATION.txt pour la premiere installation."
}
$sourcePath = (Resolve-Path -LiteralPath $Source).Path
$sitePath = (Resolve-Path -LiteralPath $Site).Path
if ($sourcePath -eq $sitePath -or $sourcePath.StartsWith($sitePath+'\',[StringComparison]::OrdinalIgnoreCase)) {
    throw 'Extraire le ZIP en dehors du site avant de lancer ce script.'
}
if (Test-Path -LiteralPath $Sauvegarde) { throw 'Nom de sauvegarde deja utilise. Reessayer.' }
$release = Get-Content -Raw -LiteralPath (Join-Path $Source 'mobile-release.json') | ConvertFrom-Json
if ($release.id -ne 'fr.floxiby.dragonstream.phone' -or $release.version -ne '0.2.0' -or $release.build -ne 20) {
    throw 'Version mobile inattendue.'
}
$old = Join-Path $Site 'mobile-release.json'
if (Test-Path -LiteralPath $old) {
    $previous = Get-Content -Raw -LiteralPath $old | ConvertFrom-Json
    if ($previous.id -ne $release.id -or [int]$previous.build -gt [int]$release.build) { throw 'Retour en arriere refuse.' }
}
$full = Test-Path -LiteralPath (Join-Path $Source 'applications\index.html')
if ($full) {
    $hashLine = Get-Content -LiteralPath (Join-Path $Source 'applications\SHA256SUMS.txt') -Raw
    $sha = (Get-FileHash -LiteralPath (Join-Path $Source 'applications\DragonStream-Mobile-0.2.0.apk') -Algorithm SHA256).Hash
    if ($sha -ne ($hashLine -split '\s+')[0]) { throw 'APK incomplet.' }
}
foreach ($item in @('index.html','main.dart.wasm','flutter_bootstrap.js','dragon-worker.js','manifest.json','version.json')) {
    if ((Get-Item -LiteralPath (Join-Path $Source $item)).Length -lt 1) { throw "Fichier absent ou vide : $item" }
}
Copy-Item -LiteralPath $Source -Destination $Stage -Recurse
$config = Join-Path $Site 'config.json'
if (Test-Path -LiteralPath $config) { Copy-Item -LiteralPath $config -Destination $Stage -Force }
if (-not $full) {
    $apps = Join-Path $Site 'applications'
    if (Test-Path -LiteralPath $apps) { Copy-Item -LiteralPath $apps -Destination $Stage -Recurse }
    # Do not advertise a new APK until the signed file is available.
    Remove-Item -LiteralPath (Join-Path $Stage 'mobile-release.json')
    if (Test-Path -LiteralPath $old) { Copy-Item -LiteralPath $old -Destination $Stage }
}
Move-Item -LiteralPath $Site -Destination $Sauvegarde
try {
    Move-Item -LiteralPath $Stage -Destination $Site
} catch {
    if (-not (Test-Path -LiteralPath $Site)) { Move-Item -LiteralPath $Sauvegarde -Destination $Site }
    throw
}
Write-Host "Sauvegarde de l'ancien site : $Sauvegarde"
if ($full) { Write-Host 'Dragon Stream 0.2.0 : PWA et APK en place.' }
else { Write-Host 'Dragon Stream 0.2.0 : PWA seule. Page Applications et APK precedents conserves.' }
Write-Host 'Relance la PWA depuis son icone actuelle. Caddy et Jellyfin sont inchanges.'
