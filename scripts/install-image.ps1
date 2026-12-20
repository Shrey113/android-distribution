<#
Downloads, verifies and unpacks an Android image release from
https://github.com/Shrey113/android-distribution/releases

    .\scripts\install-image.ps1                                  # newest release (pre-releases included)
    .\scripts\install-image.ps1 -Tag v17.0.0-16373615-9
    .\scripts\install-image.ps1 -Dest D:\android-images -Target android-17-x86_64

Steps: images.json + images.json.sig -> SSH signature check against keys/allowed_signers
(ssh-keygen -Y verify, namespace android-release, signer android-build-server) -> download the
archive (or its .partNNN chunks) -> SHA-256 of every chunk and of the whole archive -> extract.
Nothing is trusted before the signature passes. Works in Windows PowerShell 5.1 and PowerShell 7.
#>
param(
    [string]$Tag = '',
    [string]$Target = 'android-17-x86_64',
    [string]$Dest = (Join-Path $env:LOCALAPPDATA 'android-distribution\images'),
    [string]$Repo = 'Shrey113/android-distribution',
    [switch]$KeepArchive
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is many times slower with the progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$signerId = 'android-build-server'
$namespace = 'android-release'
$headers = @{ 'User-Agent' = 'android-distribution-installer'; 'Accept' = 'application/vnd.github+json' }

function Say($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Get-Sha256($path) { (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLowerInvariant() }

# 1. Pick the release
if ($Tag) {
    $release = Invoke-RestMethod -Headers $headers "https://api.github.com/repos/$Repo/releases/tags/$Tag"
} else {
    # Windows PowerShell 5.1 passes a JSON array down the pipeline as one object: unroll it first.
    $list = Invoke-RestMethod -Headers $headers "https://api.github.com/repos/$Repo/releases?per_page=20"
    $release = $null
    foreach ($r in $list) {
        if ($r.draft -or $r.tag_name -like '*pipeline-test*') { continue }
        if (@($r.assets | ForEach-Object { $_.name }) -contains 'images.json') { $release = $r; break }
    }
    if (-not $release) { throw "No release with images.json found in $Repo" }
}
Say "Release $($release.tag_name)$(if ($release.prerelease) { ' (pre-release)' })"
$assets = @{}
foreach ($a in $release.assets) { $assets[$a.name] = $a.browser_download_url }

$work = Join-Path $Dest ".download-$($release.tag_name)"
New-Item -ItemType Directory -Force -Path $work | Out-Null
function Get-Asset($name) {
    if (-not $assets.ContainsKey($name)) { throw "Release $($release.tag_name) has no asset $name" }
    $out = Join-Path $work $name
    Invoke-WebRequest -UseBasicParsing -Headers @{ 'User-Agent' = $headers['User-Agent'] } -Uri $assets[$name] -OutFile $out
    return $out
}

# 2. Manifest + signature
$manifestPath = Get-Asset 'images.json'
$sigPath = Get-Asset 'images.json.sig'
$allowed = Join-Path $PSScriptRoot '..\keys\allowed_signers'
if (-not (Test-Path $allowed)) {
    $allowed = Join-Path $work 'allowed_signers'
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/$Repo/main/keys/allowed_signers" -OutFile $allowed
}
$sshKeygen = (Get-Command ssh-keygen.exe -ErrorAction SilentlyContinue).Source
if (-not $sshKeygen) { $sshKeygen = "$env:WINDIR\System32\OpenSSH\ssh-keygen.exe" }
if (-not (Test-Path $sshKeygen)) {
    throw "ssh-keygen not found: install the Windows 'OpenSSH Client' optional feature to verify the release signature"
}
Say 'Verifying images.json signature'
# cmd's < redirect feeds the exact bytes; a PowerShell pipe would re-encode them and break the check.
$verify = cmd.exe /c "`"$sshKeygen`" -Y verify -f `"$allowed`" -I $signerId -n $namespace -s `"$sigPath`" < `"$manifestPath`" 2>&1"
if ($LASTEXITCODE -ne 0) { throw "images.json signature is NOT valid: $verify" }
Write-Host "    $verify" -ForegroundColor Green

$manifest = Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
$entry = $manifest.releases.$Target
if (-not $entry) { throw "images.json has no release for $Target (has: $(($manifest.releases.PSObject.Properties.Name) -join ', '))" }
Say "$Target $($entry.version): $($entry.file) ($([math]::Round($entry.size_bytes / 1GB, 2)) GB)"

# 3. Archive (whole, or reassembled from chunks), every piece checked
$archive = Join-Path $work $entry.file
if ($entry.chunks) {
    $out = [IO.File]::Create($archive)
    try {
        foreach ($c in ($entry.chunks | Sort-Object index)) {
            Say "Downloading $($c.file)"
            $part = Get-Asset $c.file
            if ((Get-Sha256 $part) -ne $c.sha256) { throw "$($c.file) SHA-256 mismatch" }
            $in = [IO.File]::OpenRead($part); try { $in.CopyTo($out) } finally { $in.Dispose() }
            Remove-Item -LiteralPath $part
        }
    } finally { $out.Dispose() }
} else {
    Say "Downloading $($entry.file)"
    $archive = Get-Asset $entry.file
}
Say 'Checking archive SHA-256'
if ((Get-Item -LiteralPath $archive).Length -ne [int64]$entry.size_bytes) { throw 'archive size mismatch' }
if ((Get-Sha256 $archive) -ne $entry.sha256) { throw 'archive SHA-256 mismatch' }
Write-Host '    OK' -ForegroundColor Green

# 4. Extract
$imageDir = Join-Path $Dest "$Target-$($entry.version)"
if (Test-Path $imageDir) { Remove-Item -Recurse -Force -LiteralPath $imageDir }
New-Item -ItemType Directory -Force -Path $imageDir | Out-Null
Say "Extracting to $imageDir"
& "$env:WINDIR\System32\tar.exe" -xzf $archive -C $imageDir
if ($LASTEXITCODE -ne 0) { throw "extract failed ($LASTEXITCODE)" }

# The image's own manifest lists the SHA-256 of each file it boots from.
$imageJson = Join-Path $imageDir 'image.json'
if (Test-Path $imageJson) {
    $img = Get-Content -Raw -LiteralPath $imageJson | ConvertFrom-Json
    foreach ($p in $img.files.PSObject.Properties) {
        $f = Join-Path $imageDir $p.Name
        if (-not (Test-Path $f) -or (Get-Sha256 $f) -ne $p.Value.sha256) { throw "$($p.Name) does not match image.json" }
    }
    Write-Host "    image.json files verified ($(@($img.files.PSObject.Properties).Count))" -ForegroundColor Green
}
if (-not $KeepArchive) { Remove-Item -Recurse -Force -LiteralPath $work }

Write-Host ''
Write-Host "Image ready: $imageDir" -ForegroundColor Green
Write-Host 'Boot it with the make-own-android host stack (Administrator PowerShell):'
Write-Host "    .\scripts\run_host_stack.ps1 -ImageDir `"$imageDir`" -ResetData -KeepRunning -BootTimeoutSeconds 180"
