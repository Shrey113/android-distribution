<#
Downloads and verifies an Android image for Desktop Subsystem for Android from
https://github.com/Shrey113/android-distribution, the way the DSA service does: through the
signed image list in the release "images".

    .\scripts\install-image.ps1                          # newest Android 17 image, pre-release list
    .\scripts\install-image.ps1 -Channel stable
    .\scripts\install-image.ps1 -Version 17.0.0-16373615-9
    .\scripts\install-image.ps1 -Major 16 -Dest D:\dsa-images

1. images[-prerelease].json + its .ssh-sig: SSH signature checked against keys/allowed_signers
   (ssh-keygen -Y verify, signer android-build-server, namespace android-release). Nothing in
   the list is used before that passes. (The list's .sig is the Ed25519 signature the DSA host
   checks with keys/images-list.pub.)
2. Every file the list names is downloaded and its size and SHA-256 checked.
3. image.json's own file hashes are checked too.
Works in Windows PowerShell 5.1 and PowerShell 7.
#>
param(
    [int]$Major = 17,
    [string]$Version = '',
    [ValidateSet('prerelease', 'stable')]
    [string]$Channel = 'prerelease',
    [string]$Dest = (Join-Path $env:LOCALAPPDATA 'android-distribution\images'),
    [string]$Repo = 'Shrey113/android-distribution',
    [switch]$ResetData,
    [string]$DsaExe = ''
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is many times slower with the progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ua = @{ 'User-Agent' = 'android-distribution-installer' }

function Say($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Get-Sha256($path) { (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLowerInvariant() }
# Windows 10 1803+ ships curl.exe: it retries dropped connections and resumes a partial file
# (-C -), which matters for the 1.7 GB system disk. Invoke-WebRequest is the fallback.
$curl = "$env:WINDIR\System32\curl.exe"
function Get-File($url, $out, [switch]$Resume) {
    if (Test-Path $curl) {
        $resumeArgs = if ($Resume) { @('-C', '-') } else { @() }
        & $curl -fL --retry 10 --retry-all-errors --retry-delay 3 --connect-timeout 30 -sS `
            -A $ua['User-Agent'] @resumeArgs -o $out $url
        if ($LASTEXITCODE -ne 0) { throw "download failed ($LASTEXITCODE): $url (run the script again to resume)" }
    } else {
        Invoke-WebRequest -UseBasicParsing -Headers $ua -Uri $url -OutFile $out
    }
}

$work = Join-Path $Dest '.download'
New-Item -ItemType Directory -Force -Path $work | Out-Null

# 1. The signed list
$listName = if ($Channel -eq 'stable') { 'images.json' } else { 'images-prerelease.json' }
$base = "https://github.com/$Repo/releases/download/images"
$list = Join-Path $work $listName
$listSig = "$list.ssh-sig"
Say "Downloading $listName"
Get-File "$base/$listName" $list
Get-File "$base/$listName.ssh-sig" $listSig

$allowed = Join-Path $PSScriptRoot '..\keys\allowed_signers'
if (-not (Test-Path $allowed)) {
    $allowed = Join-Path $work 'allowed_signers'
    Get-File "https://raw.githubusercontent.com/$Repo/main/keys/allowed_signers" $allowed
}
$sshKeygen = (Get-Command ssh-keygen.exe -ErrorAction SilentlyContinue).Source
if (-not $sshKeygen) { $sshKeygen = "$env:WINDIR\System32\OpenSSH\ssh-keygen.exe" }
if (-not (Test-Path $sshKeygen)) {
    throw "ssh-keygen not found: install the Windows 'OpenSSH Client' optional feature to verify the list"
}
Say "Verifying $listName signature"
# cmd's < redirect feeds the exact bytes; a PowerShell pipe would re-encode them and break the check.
$verify = cmd.exe /c "`"$sshKeygen`" -Y verify -f `"$allowed`" -I android-build-server -n android-release -s `"$listSig`" < `"$list`" 2>&1"
if ($LASTEXITCODE -ne 0) { throw "$listName signature is NOT valid: $verify" }
Write-Host "    $verify" -ForegroundColor Green

# 2. Pick the image
$manifest = Get-Content -Raw -LiteralPath $list | ConvertFrom-Json
if ($manifest.format -ne 1) { throw "$listName has format $($manifest.format); this script reads format 1" }
$images = @($manifest.images | Where-Object { $_.android_major -eq $Major })
if ($Version) { $images = @($images | Where-Object { $_.version -eq $Version }) }
$image = $images | Sort-Object { [int64]$_.build } | Select-Object -Last 1
if (-not $image) { throw "No Android $Major image$(if ($Version) { " $Version" }) in $listName" }
$total = ($image.files | Measure-Object -Property size -Sum).Sum
Say "Image $($image.version) (Android $($image.android_major), build $($image.build)), $([math]::Round($total / 1GB, 2)) GB"

# 3. Files, each checked against the list
$imageDir = Join-Path $Dest $image.version
New-Item -ItemType Directory -Force -Path $imageDir | Out-Null
foreach ($f in $image.files) {
    if ($f.name -notmatch '^[A-Za-z0-9._-]+$') { throw "unsafe file name in list: $($f.name)" }
    $out = Join-Path $imageDir $f.name
    if ((Test-Path $out) -and (Get-Item $out).Length -eq [int64]$f.size -and (Get-Sha256 $out) -eq $f.sha256) {
        Write-Host "    have $($f.name)"
        continue
    }
    Write-Host "    downloading $($f.name) ($([math]::Round($f.size / 1MB, 1)) MB)"
    # A .part left by an interrupted run is resumed, unless it is already too big.
    if ((Test-Path "$out.part") -and (Get-Item "$out.part").Length -gt [int64]$f.size) { Remove-Item -Force "$out.part" }
    Get-File $f.url "$out.part" -Resume
    if ((Get-Item "$out.part").Length -ne [int64]$f.size) { throw "$($f.name): size mismatch" }
    if ((Get-Sha256 "$out.part") -ne $f.sha256) { Remove-Item -Force "$out.part"; throw "$($f.name): SHA-256 mismatch (removed; run again)" }
    Move-Item -Force "$out.part" $out
}

# 4. image.json's own hashes
$img = Get-Content -Raw -LiteralPath (Join-Path $imageDir 'image.json') | ConvertFrom-Json
foreach ($p in $img.files.PSObject.Properties) {
    $f = Join-Path $imageDir $p.Name
    if ((Test-Path $f) -and (Get-Sha256 $f) -ne $p.Value.sha256) { throw "$($p.Name) does not match image.json" }
}
Remove-Item -Recurse -Force -LiteralPath $work

# 5. Warn or reset existing DSA user data if switching KeyMint backends (prevents filecrypto_failed -> recovery loop)
$kmBackend = if ($img.kernel_cmdline -match 'androidboot\.vendor\.apex\.com\.android\.hardware\.keymint=none') {
    'dsa-keymint (host-rooted TPM key)'
} elseif ($img.kernel_cmdline -match 'androidboot\.vendor\.apex\.com\.android\.hardware\.keymint=([^\s]+)') {
    $Matches[1]
} else {
    'default'
}
$dsaCmd = if ($DsaExe) { $DsaExe } else { (Get-Command dsa.exe -ErrorAction SilentlyContinue).Source }
if ($ResetData) {
    if ($dsaCmd -and (Test-Path $dsaCmd)) {
        Say "Resetting existing DSA user data via $dsaCmd reset-data --yes"
        & $dsaCmd reset-data --yes
        if ($LASTEXITCODE -ne 0) { throw "dsa.exe reset-data failed (exit $LASTEXITCODE)" }
    } else {
        Write-Warning "-ResetData was specified, but dsa.exe was not found (pass -DsaExe <path>)."
    }
}

Write-Host ''
Write-Host "Image ready: $imageDir" -ForegroundColor Green
Write-Host "KeyMint backend: $kmBackend" -ForegroundColor Cyan
Write-Host 'IMPORTANT: If you previously booted a different Android image (e.g. upstream DSA with' -ForegroundColor Yellow
Write-Host 'dsa-keymint), its /data disk cannot be decrypted by this image (filecrypto_failed /' -ForegroundColor Yellow
Write-Host 'reboot into recovery). Reset user data once before first boot:' -ForegroundColor Yellow
Write-Host '    dsa.exe reset-data --yes' -ForegroundColor Yellow
Write-Host 'Or boot with the make-own-android host stack (Administrator PowerShell):'
Write-Host "    .\scripts\run_host_stack.ps1 -ImageDir `"$imageDir`" -ResetData -KeepRunning -BootTimeoutSeconds 180"
