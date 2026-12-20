# Installation Guide

## Prerequisites
- Windows 10/11 (x86_64) with Hyper-V / Virtual Machine Platform available
- Hardware virtualization enabled in BIOS/UEFI (Intel VT-x / AMD-V)
- Windows **OpenSSH Client** (built in on Windows 10 1809+; used to verify the release signature)
- The DSA Windows host stack (`dsa-hostd`, `dsa-wm`, `dsa-gfx`, `dsa`) from `make-own-android` (`scripts\build_all.ps1 -BuildEngine`)

## 1. Download and verify the image
```powershell
git clone https://github.com/Shrey113/android-distribution
cd android-distribution
powershell -ExecutionPolicy Bypass -File .\scripts\install-image.ps1
```
The script picks the newest release (or `-Tag v17.0.0-16373615-9`), verifies `images.json.sig` against
`keys/allowed_signers`, checks the SHA-256 of every chunk, the archive and each image file, and extracts to
`%LOCALAPPDATA%\android-distribution\images\android-17-x86_64-<version>` (change with `-Dest`).

Manual check, if you'd rather:
```powershell
cmd /c "ssh-keygen -Y verify -f keys\allowed_signers -I android-build-server -n android-release -s images.json.sig < images.json"
```

## 2. Boot it (Administrator PowerShell, in make-own-android)
```powershell
.\scripts\run_host_stack.ps1 -ImageDir "$env:LOCALAPPDATA\android-distribution\images\android-17-x86_64-17.0.0-16373615-9" -ResetData -KeepRunning -BootTimeoutSeconds 180
```
- `-ResetData` on the first boot of a new image: its keys differ from an older data disk's.
- The image is signed with this distribution's own keys, not the upstream DSA release key. A host built without a
  built-in AVB key boots it as verified-boot **orange** (unlocked), which is expected. A host that has the upstream
  DSA key built in refuses it.
