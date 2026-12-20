# Changelog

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
