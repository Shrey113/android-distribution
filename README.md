# android-distribution

Android images for **Desktop Subsystem for Android (DSA)** with the `DesktopSystemBridge` system app, published the same way as [thisisthepy/desktop-subsystem-for-android](https://github.com/thisisthepy/desktop-subsystem-for-android/releases):

- one release per image, `android-<version>`, whose assets are the image's files
- one release, [`images`](https://github.com/Shrey113/android-distribution/releases/tag/images), that holds the signed image lists the DSA service reads

| Image | Android | Arch | Status |
|---|---|---|---|
| [17.0.0-16373615-9](https://github.com/Shrey113/android-distribution/releases/tag/android-17.0.0-16373615-9) | 17 (AOSP 16373615) | x86_64 | Pre-release |

## Install
```powershell
git clone https://github.com/Shrey113/android-distribution
cd android-distribution
powershell -ExecutionPolicy Bypass -File .\scripts\install-image.ps1
```
Or point a DSA host at the list itself (see [Installation](INSTALLATION.md#use-the-list-from-a-dsa-host)).

- [Installation Guide](INSTALLATION.md)
- [Downloads & Release Assets](DOWNLOADS.md)
- [Security & Verification](SECURITY.md)
- [Changelog](CHANGELOG.md)
