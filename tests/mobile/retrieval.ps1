$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
# Only simulate gh. Never create or upload signing material in this test.
$folder = Join-Path $env:RUNNER_TEMP 'mock'
New-Item -ItemType Directory -Path $folder | Out-Null
$script = Get-Content scripts/Finaliser.ps1 -Raw
[void][scriptblock]::Create($script)
$script.Replace("Invoke-Item -LiteralPath `$Base","Write-Host `$Base").Replace("[Environment]::GetFolderPath('DesktopDirectory')",'"$env:RUNNER_TEMP"') | Set-Content -Path "$folder\Finaliser.ps1"
Set-Content -Path "$folder\Signature-Mobile.ps1" -Value '# mock'
$global:attemptNo = 1
function gh {
    $global:LASTEXITCODE = 0
    if ($args[1] -eq 'view') {
        if ($args[2] -ne '53342221505') { throw 'run' }
        $conclusion = if ($global:attemptNo -eq 1) { 'failure' } else { 'success' }
        @{attempt=$global:attemptNo;headSha='f089080bed430069510bc178e5c495fe9896c5c3';status='completed';conclusion=$conclusion} | ConvertTo-Json
    } elseif ($args[1] -eq 'rerun') {
        $global:attemptNo++
    } elseif ($args[1] -eq 'download') {
        $outDir = $args[-1]
        $path = Join-Path $outDir 'www\applications'
        New-Item -ItemType Directory -Path $path -Force | Out-Null
        $apk = Join-Path $path 'DragonStream-Mobile-0.2.0.apk'
        Set-Content $apk 'sample'
        Set-Content (Join-Path $path 'SHA256SUMS.txt') (Get-FileHash $apk -Algorithm SHA256).Hash
        Set-Content (Join-Path $outDir 'DragonStream-Mobile-0.2.0.cert-sha256') 'fake'
    } elseif ($args[1] -eq 'get') { 'fake' } else { throw 'unexpected gh call' }
}
& "$folder\Finaliser.ps1"
if ($global:attemptNo -ne 2) { throw 'relaunch' }
