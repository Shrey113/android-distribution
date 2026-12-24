# Installation

## You need
- Windows 11 on an x86_64 PC
- Virtual Machine Platform turned on in Windows features
- Virtualization turned on in the BIOS (Intel VT-x or AMD-V)

## With ADB Device Manager
Open the Hyper-V Android setup in the app. It checks the PC, downloads the engine, and lists the Android versions to choose from.

- **Update the engine:** step 2 shows "Update tools" when a newer engine is out.
- **Update Android:** step 3 shows a new version of your Android under "Android updates". Your apps and data stay.
- **Change between Android 17 and Android 16:** press Download beside the other one. Each Android keeps its own apps and data on the PC, so changing back finds them again.

## Without the app
[`scripts/install-image.ps1`](scripts/install-image.ps1) downloads an image and checks it. It needs the OpenSSH Client, which is part of Windows.

```powershell
git clone https://github.com/Shrey113/android-distribution
cd android-distribution
powershell -ExecutionPolicy Bypass -File .\scripts\install-image.ps1 -Channel stable
```

This takes the newest Android 17. Add `-Major 16` for Android 16, or `-Version 17.0.0-16373615-12` for one image. The script:
1. checks the signature of the list,
2. downloads each file and checks its size and SHA-256 against the list,
3. checks the SHA-256 values in `image.json`.

The image goes to `%LOCALAPPDATA%\android-distribution\images\<version>`. `-Dest` changes that. Run it again after a broken download: files that are complete are skipped.

## Use the list from another DSA host
Set the `update` section of the host's configuration:
```json
"update": {
  "list_url": "https://github.com/Shrey113/android-distribution/releases/download/images/images.json",
  "trusted_keys": ["f38848a94614af9746611dc2a6e5a3513fc4cc4785a7cc1817066e190901e6aa"]
}
```
The images are signed with this distribution's own keys. A host with another project's AVB key built in refuses them.

## Android restarts into recovery (`filecrypto_failed`)
The data disk was encrypted by another kind of image. These images use software KeyMint (`rust_nonsecure`); the original DSA images use `dsa-keymint`.

The engine in this repository keeps the data of each kind apart, so this does not happen with it. With another host, reset the data. **This erases the apps and data in that Android:**
```powershell
dsa.exe reset-data --yes
```
