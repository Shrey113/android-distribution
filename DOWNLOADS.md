# Downloads

Release assets are hosted via **GitHub Releases** (never committed to Git).

| Release | Target | Android | Archive | Status |
|---|---|---|---|---|
| [v17.0.0-16373615-9](https://github.com/Shrey113/android-distribution/releases/tag/v17.0.0-16373615-9) | `android-17-x86_64` | 17 (AOSP build 16373615) | `android-17-x86_64-17.0.0-16373615-9.tar.gz` (1.17 GB) | Pre-release |

Each release carries:
- `images.json`: schema v2 manifest (archive name, size, SHA-256, and `.partNNN` chunks when the archive is over 1800 MiB)
- `images.json.sig`: ED25519 SSH signature (`ssh-keygen -Y sign -n android-release`), checked against [`keys/allowed_signers`](keys/allowed_signers)
- the archive itself, or its `*.tar.gz.partNNN` chunks

A copy of each published manifest is kept in [`manifests/`](manifests/).

**Easiest:** [`scripts/install-image.ps1`](scripts/install-image.ps1) downloads, verifies and extracts in one step (see [Installation](INSTALLATION.md)).

## What's in the image archive
| File | What it is |
|---|---|
| `system.vhdx` | Read-only system disk: super partition (system, vendor, product, system_ext, odm…), vbmeta, boot, init_boot, vendor_boot |
| `data.vhdx` | Empty template of the user data disk (misc, metadata, userdata) |
| `initrd.img` | Vendor + generic ramdisks |
| `bzImage` | Guest kernel (DSA prebuilt) |
| `image.json`, `image.json.sig` | Version, kernel command line, SHA-256 of every file, signed with the image's AVB key |
| `arm-translation.zip` | Default ARM64 translation package (Digitalis / berberis, Apache-2.0) |
| `NOTICE.xml.gz` | Open-source license notices of everything in the image |
