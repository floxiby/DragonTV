# Dragon Stream Mobile - generate the persistent signing key locally and upload it only to GitHub Actions secrets.
# Requires GitHub CLI (gh) and a JDK (keytool). Run in PowerShell as yourself, not as administrator.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$Repo = 'floxiby/DragonTV'
$Alias = 'dragon-stream-mobile'
$KeyDir = Join-Path $env:LOCALAPPDATA 'DragonStreamMobile\Signing'
$KeyFile = Join-Path $KeyDir 'dragon-stream-mobile.p12'
$Gh = Get-Command gh -ErrorAction SilentlyContinue
$Keytool = Get-Command keytool -ErrorAction SilentlyContinue
if (-not $Gh -or -not $Keytool) {
    throw 'Installe GitHub CLI (winget install --id GitHub.cli -e) et Java JDK 21 (winget install --id EclipseAdoptium.Temurin.21.JDK -e), puis ouvre un nouveau PowerShell.'
}
function Assert-Exit([string]$Operation) {
    if ($LASTEXITCODE -ne 0) { throw "$Operation a echoue (code $LASTEXITCODE)." }
}
# Windows PowerShell 5.1 can emit an array (including an empty array) as a single
# pipeline object. Enumerate JSON arrays explicitly instead of piping to ForEach-Object.
function Read-RepoList([string]$Json) {
    $Json = $Json.Trim()
    if (-not ($Json.StartsWith('[') -and $Json.EndsWith(']'))) {
        throw 'Reponse GitHub inattendue. Arret pour proteger la cle existante.'
    }
    $rows = ConvertFrom-Json -InputObject $Json
    foreach ($row in $rows) {
        if ($null -eq $row -or $null -eq $row.PSObject.Properties['name']) {
            throw 'Reponse GitHub invalide. Arret pour proteger la cle existante.'
        }
        $row
    }
}
function Set-RepoSecret([string]$Name, [string]$Value) {
    # Write directly to stdin without adding a newline or exposing the value in command arguments.
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $Gh.Source
    $psi.Arguments = "secret set $Name --repo $Repo"
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    try {
        $p.StandardInput.Write($Value)
        $p.StandardInput.Close()
        $p.WaitForExit()
        if ($p.ExitCode -ne 0) { throw "Echec de la configuration du secret $Name." }
    } finally { $p.Dispose() }
}
& $Gh.Source auth status --hostname github.com
if ($LASTEXITCODE -ne 0) {
    & $Gh.Source auth login --hostname github.com --web
    Assert-Exit 'Connexion GitHub'
}
$permissionText = & $Gh.Source repo view $Repo --json viewerPermission
Assert-Exit 'Verification des droits'
if (($permissionText | ConvertFrom-Json).viewerPermission -ne 'ADMIN') {
    throw "Droits administrateur requis sur $Repo."
}
$secretText = & $Gh.Source secret list --repo $Repo --json name
Assert-Exit 'Verification des secrets'
$secretNames = @(foreach ($secret in (Read-RepoList ($secretText -join "`n"))) { $secret.name })
$variableText = & $Gh.Source variable list --repo $Repo --json name,value
Assert-Exit 'Verification de la signature enregistree'
$existing = @(foreach ($variable in (Read-RepoList ($variableText -join "`n"))) {
    if ($variable.name -eq 'DRAGON_MOBILE_SIGNING_CERT_SHA256') { $variable }
})
$hasAnySecret = ($secretNames -contains 'DRAGON_MOBILE_SIGNING_KEY') -or ($secretNames -contains 'DRAGON_MOBILE_SIGNING_PASSWORD')
if ($hasAnySecret -and $existing.Count -eq 0) {
    throw 'Des secrets de signature existent deja sans empreinte. Arret pour ne pas remplacer une cle existante.'
}
if ($existing.Count -gt 0 -and -not (Test-Path -LiteralPath $KeyFile)) {
    throw "Une signature est deja configuree. Restaure ta cle originale dans $KeyFile. Ne genere surtout pas de nouvelle cle."
}
$secure = Read-Host 'Mot de passe de la cle (16 caracteres ASCII minimum, a conserver dans ton gestionnaire de mots de passe)' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
$certFile = $null
try {
    if ($password -notmatch '^[!-~]{16,}$') {
        throw 'Choisis au moins 16 caracteres ASCII imprimables, sans espace.'
    }
    $env:DRAGON_MOBILE_KEYTOOL_PASSWORD = $password
    New-Item -ItemType Directory -Path $KeyDir -Force | Out-Null
    if (-not (Test-Path -LiteralPath $KeyFile)) {
        & $Keytool.Source -genkeypair -storetype PKCS12 -keystore $KeyFile -alias $Alias -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=Dragon Stream Mobile, O=Dragon Stream' -storepass:env DRAGON_MOBILE_KEYTOOL_PASSWORD -keypass:env DRAGON_MOBILE_KEYTOOL_PASSWORD
        Assert-Exit 'Generation de la cle'
    }
    $certFile = Join-Path ([System.IO.Path]::GetTempPath()) ("dragon-stream-mobile-cert-" + [Guid]::NewGuid().ToString() + ".der")
    & $Keytool.Source -exportcert -storetype PKCS12 -keystore $KeyFile -alias $Alias -storepass:env DRAGON_MOBILE_KEYTOOL_PASSWORD -file $certFile
    Assert-Exit 'Lecture du certificat'
    $fingerprint = (Get-FileHash -LiteralPath $certFile -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($existing.Count -gt 0 -and $existing[0].value.ToLowerInvariant() -ne $fingerprint) {
        throw 'Cette cle ne correspond pas au certificat deja enregistre. Arret sans modification.'
    }
    if ($existing.Count -eq 0) {
        & $Gh.Source variable set DRAGON_MOBILE_SIGNING_CERT_SHA256 --repo $Repo --body $fingerprint
        Assert-Exit 'Enregistrement de l empreinte publique'
    }
    if (($secretNames -contains 'DRAGON_MOBILE_SIGNING_KEY') -and ($secretNames -contains 'DRAGON_MOBILE_SIGNING_PASSWORD')) {
        Write-Host 'La signature est deja configuree et correspond a ta cle locale.'
    } else {
        $keyBase64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($KeyFile))
        Set-RepoSecret 'DRAGON_MOBILE_SIGNING_KEY' $keyBase64
        Set-RepoSecret 'DRAGON_MOBILE_SIGNING_PASSWORD' $password
        Write-Host 'Signature permanente configuree.'
    }
    Write-Host "Empreinte publique SHA-256 : $fingerprint"
    Write-Host "Sauvegarde ce fichier dans un emplacement prive et conserve le mot de passe separement : $KeyFile"
    Write-Host 'Ne publie jamais la cle, ni son mot de passe. Ne supprime pas ce fichier.'
} finally {
    Remove-Item Env:\DRAGON_MOBILE_KEYTOOL_PASSWORD -ErrorAction SilentlyContinue
    if ($certFile) { Remove-Item -LiteralPath $certFile -ErrorAction SilentlyContinue }
    $password = $null
    if (Get-Variable keyBase64 -ErrorAction SilentlyContinue) { Remove-Variable keyBase64 }
    $secure.Dispose()
}
