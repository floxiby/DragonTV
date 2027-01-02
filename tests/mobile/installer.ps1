$ErrorActionPreference = 'Stop'
foreach ($file in @('scripts/Signature-Mobile.ps1','applications/Mettre-a-jour.ps1')) {
    [void][scriptblock]::Create((Get-Content -Raw -LiteralPath $file))
}
$root = Join-Path $env:RUNNER_TEMP 'test-existing'
$zip = Join-Path $env:RUNNER_TEMP 'test-package'
$www = Join-Path $root 'www'
$new = Join-Path $zip 'www'
$apps = Join-Path $new 'applications'
New-Item -ItemType Directory -Force -Path $new,(Join-Path $www 'applications') | Out-Null
Set-Content (Join-Path $www 'index.html') 'old'
Set-Content (Join-Path $www 'applications/index.html') 'original'
Set-Content (Join-Path $www 'config.json') '{"saved":true}'
Copy-Item applications/Mettre-a-jour.ps1 $zip
foreach ($item in @('index.html','main.dart.wasm','flutter_bootstrap.js','dragon-worker.js','manifest.json','version.json','config.json')) {
    Set-Content (Join-Path $new $item) 'new'
}
Set-Content (Join-Path $new 'mobile-release.json') '{"build":20,"version":"0.2.0","id":"fr.floxiby.dragonstream.phone"}'
$command = Join-Path $zip 'Mettre-a-jour.ps1'
& $command -Racine $root
if ((Get-Content (Join-Path $www 'applications/index.html')) -ne 'original' -or
    (Test-Path (Join-Path $www 'mobile-release.json'))) { throw 'PWA-only failed' }
Start-Sleep -Seconds 2
New-Item -ItemType Directory -Force -Path $apps | Out-Null
Set-Content (Join-Path $apps 'index.html') 'updated'
$apk = Join-Path $apps 'DragonStream-Mobile-0.2.0.apk'
Set-Content $apk 'sample'
Set-Content (Join-Path $apps 'SHA256SUMS.txt') 'invalid'
try { & $command -Racine $root; throw 'corruption ignored' } catch {
    if ($_.Exception.Message -ne 'APK incomplet.') { throw }
}
Set-Content (Join-Path $apps 'SHA256SUMS.txt') (Get-FileHash $apk -Algorithm SHA256).Hash
& $command -Racine $root
if ((Get-Content (Join-Path $www 'applications/index.html')) -ne 'updated' -or
    -not (Test-Path (Join-Path $www 'mobile-release.json')) -or
    -not (Get-Content (Join-Path $www 'config.json') | ConvertFrom-Json).saved -or
    @(Get-ChildItem -Directory $root -Filter 'sauvegarde-*').Count -ne 2) { throw 'full package failed' }
