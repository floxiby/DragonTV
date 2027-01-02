# Use the mobile-only key setup from this directory. No TV workflow is used.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$Repo = 'floxiby/DragonTV'
$Run = '53342221505'
$Commit = 'f089080bed430069510bc178e5c495fe9896c5c3'
$Base = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'DragonStream-Mobile-0.2.0'
if (Test-Path -LiteralPath $Base) { $Base += '-' + (Get-Date -Format 'yyyyMMdd-HHmmss') }
& (Join-Path $PSScriptRoot 'Signature-Mobile.ps1')
function Get-MobileRun {
    $data = & gh run view $Run --repo $Repo --json headSha,status,conclusion,attempt
    if ($LASTEXITCODE -ne 0) { throw 'Lecture du traitement GitHub impossible.' }
    $runInfo = ($data -join "`n") | ConvertFrom-Json
    if ($runInfo.headSha -ne $Commit) { throw 'Revision de signature inattendue.' }
    return $runInfo
}
$state = Get-MobileRun
if ($state.status -eq 'completed' -and $state.conclusion -ne 'success') {
    Write-Host 'Lancement de la signature de la 0.2.0 sur GitHub...'
    & gh run rerun $Run --failed --repo $Repo
    if ($LASTEXITCODE -ne 0) { throw 'Relance impossible.' }
    $before = $state.attempt
    for ($i=0; $i -lt 12; $i++) {
        Start-Sleep -Seconds 5
        $state = Get-MobileRun
        if ($state.attempt -gt $before) { break }
    }
}
for ($i=0; $i -lt 120 -and $state.status -ne 'completed'; $i++) {
    Start-Sleep -Seconds 10
    $state = Get-MobileRun
    Write-Host "Signature et verification du site : $($state.status)"
}
if ($state.conclusion -ne 'success') { throw "Voir https://github.com/$Repo/actions/runs/$Run" }
New-Item -ItemType Directory -Path $Base | Out-Null
& gh run download $Run --repo $Repo -n DragonStream-Applications-0.2.0 --dir $Base
if ($LASTEXITCODE -ne 0) { throw 'Echec du telechargement du site.' }
$path = Join-Path $Base 'www\applications'
$apk = Join-Path $path 'DragonStream-Mobile-0.2.0.apk'
$certHash = (Get-Content -Raw -LiteralPath (Join-Path $Base 'DragonStream-Mobile-0.2.0.cert-sha256')).Trim()
$expected = & gh variable get DRAGON_MOBILE_SIGNING_CERT_SHA256 --repo $Repo
if ($LASTEXITCODE -ne 0 -or $certHash -ne $expected) { throw 'Certificat incoherent.' }
if ((Get-FileHash -LiteralPath $apk -Algorithm SHA256).Hash -ne ((Get-Content -LiteralPath (Join-Path $path 'SHA256SUMS.txt') -Raw) -split '\s+')[0]) { throw 'APK incomplet.' }
Write-Host "APK signe : $apk"
Write-Host "Sur le serveur, lance $Base\Mettre-a-jour.cmd"
Invoke-Item -LiteralPath $Base
