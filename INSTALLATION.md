# Installation Guide

## Prerequisites
- Windows 10/11 (x86_64) with Hyper-V / Virtual Machine Platform available
- Hardware virtualization enabled in BIOS/UEFI (Intel VT-x / AMD-V)
- Windows **OpenSSH Client** (built in on Windows 10 1809+), used to verify the list
- A DSA Windows host stack (`dsa-hostd`, `dsa-wm`, `dsa-gfx`, `dsa`), for example from `make-own-android` (`scripts\build_all.ps1 -BuildEngine`)

## Download and verify an image
```powershell
git clone https://github.com/Shrey113/android-distribution
cd android-distribution
powershell -ExecutionPolicy Bypass -File .\scripts\install-image.ps1
```
By default this picks the newest Android 17 image from `images-prerelease.json`. Use `-Channel stable`,
`-Version 17.0.0-16373615-11` or `-Major 16` to choose another. The script:
1. checks the list's signature,
2. downloads each file and checks its size and SHA-256 against the list,
3. checks `image.json`'s own hashes.

The image lands in `%LOCALAPPDATA%\android-distribution\images\<version>`; change that with `-Dest`.
If you run it again, it skips files you already have.

## Boot it (Administrator PowerShell, in make-own-android)
```powershell
.\scripts\run_host_stack.ps1 -ImageDir "$env:LOCALAPPDATA\android-distribution\images\17.0.0-16373615-11" -ResetData -KeepRunning -BootTimeoutSeconds 180
```
- Use `-ResetData` on the first boot of a new image: its keys differ from an older data disk's.
- Images are signed with this distribution's own keys, not the upstream DSA release key. A host built
  without a built-in AVB key boots them as verified-boot **orange** (unlocked), which is expected.
  A host with the upstream DSA key built in refuses them.

## Use the list from a DSA host
To have the DSA service download and update images itself, set the `update` section of the host
configuration to this repository's list and key:
```json
"update": {
  "list_url": "https://github.com/Shrey113/android-distribution/releases/download/images/images.json",
  "trusted_keys": ["f38848a94614af9746611dc2a6e5a3513fc4cc4785a7cc1817066e190901e6aa"]
}
```
A host on the pre-release channel reads `images-prerelease.json`, published beside it.

## Troubleshooting: `filecrypto_failed` or reboot into `recovery`
If Android fails during startup with `encryptWithKeystoreKey failed` / `filecrypto_failed` and reboots into `recovery`:
- This happens when an existing `data.vhdx` / `android.vhdx` was encrypted by a different KeyMint backend (for example, switching from upstream DSA's host-rooted `dsa-keymint` to this image's `com.android.hardware.keymint.rust_nonsecure`, or vice versa).
- Reset user data once so a fresh compatible data disk is created:
  ```powershell
  dsa.exe reset-data --yes
  ```
- Or run `install-image.ps1 -ResetData -DsaExe <path-to-dsa.exe>`.
