# Changelog

What changed in an image or in the engine is on its [release page](https://github.com/Shrey113/android-distribution/releases). This file is about the distribution itself.

## 2026-12-24
- The DSA engine is published here too, in the release `engine`, beside the images it runs.
- Images have a version for users, such as v2.1.1. The images from before have one now: v2.0.1 (`-9`), v2.0.2 (`-11`) and v2.0.3 (`-12`).
- Android 16 images are published in the same way as Android 17.
- `version.json` names the newest image of each Android version.

## 17.0.0-16373615-11 (stable)
- The official image of ADB Device Manager: offered as **Android 17 (Recommended)** in its Hyper-V setup.
- Desktop System Bridge v2 (`com.shrey.systembridge`): App Manager through system APIs (install in chunks, uninstall, runtime and special-access permissions, force stop, clear data, enable/disable), live calls (number, contact, answer/end, mute, speaker), volume for every stream with ringer mode and change events, notifications, media sessions and app usage.
- New system permissions for the bridge in `privapp-permissions-com.shrey.systembridge.xml`; ANSWER_PHONE_CALLS granted by default.
- Listed in `images.json` (stable) and `images-prerelease.json`; 17.0.0-16373615-9 stays listed.
- Passed `check-image.py`.
- Updated `scripts/install-image.ps1`, `README.md`, and `INSTALLATION.md` to warn and support `-ResetData` (`dsa.exe reset-data --yes`) when switching from upstream DSA (`dsa-keymint`) to `rust_nonsecure`, preventing `filecrypto_failed` / `recovery` reboot loops.

## 17.0.0-16373615-9 (pre-release)
- Published like upstream DSA: release `android-17.0.0-16373615-9` with the image files as individual assets (plus `kernel-source.tar.gz` for `bzImage`), and release `images` with the signed lists `images.json` / `images-prerelease.json` (Ed25519 `.sig` for DSA hosts, SSH `.ssh-sig`).
- First Android image: Android 17, x86_64, from AOSP CI build 16373615 (`aosp_cf_x86_64_only_phone`, security patch 2026-06-05), re-signed with this distribution's keys.
- DSA guest components built from source: dsa-channeld + su, hwcomposer, audio, codec2, sensors, camera, gnss, bluetooth, power/health/fingerprint HALs, gfxstream graphics (vulkan.ranchu, libOpenglSystemCommon), DsaAgent.
- DesktopSystemBridge (`com.shrey.systembridge`) as a privileged system_ext app, signed with the platform key.
- ARM64 translation (Digitalis) and kernel taken from the DSA image 17.0.0-16373615-16.2.
- Not included: DSA's patched framework (host-rooted KeyMint: KeyMint runs as `rust_nonsecure`) and DSA default apps (stock AOSP apps stay).
- Passed `check-image.py`; not yet boot-tested.
- `scripts/install-image.ps1` installs from the signed list: checks the signature, then the size and SHA-256 of every file.

## 0.1.0
- Initial public `android-distribution` documentation, verification keys, and manifest layout.
