# Downloads

Images are published as **GitHub Releases** (never committed to Git), in the layout of the
upstream DSA project.

## Image releases: `android-<version>`
Each image has its own release, for example
[`android-17.0.0-16373615-11`](https://github.com/Shrey113/android-distribution/releases/tag/android-17.0.0-16373615-11).
ADB Device Manager offers this image as **Android 17 (Recommended)** in Create own Android → Hyper-V (Windows 11).
Each file can be downloaded directly:

| Asset | What it is | In the list |
|---|---|---|
| `system.vhdx` | Read-only system disk: super partition (system, vendor, product, system_ext, odm…), vbmeta, boot, init_boot, vendor_boot | ✔ |
| `data.vhdx` | Empty template of the user's data disk (misc, metadata, userdata) | ✔ |
| `initrd.img` | Vendor + generic ramdisks | ✔ |
| `bzImage` | Guest kernel | ✔ |
| `image.json` | Version, kernel command line, SHA-256 of every boot file | ✔ |
| `image.json.sig` | `image.json` signed with the image's AVB key | ✔ |
| `NOTICE.xml.gz` | License notices of everything in the image | ✔ |
| `arm-translation.zip` | Default ARM64 translation package (Digitalis / berberis, Apache-2.0) | |
| `kernel-source.tar.gz` | Complete source of `bzImage` (GPL-2.0) | |

Direct links for 17.0.0-16373615-11:
* [arm-translation.zip](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/arm-translation.zip)
* [bzImage](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/bzImage)
* [data.vhdx](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/data.vhdx)
* [image.json](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/image.json)
* [image.json.sig](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/image.json.sig)
* [initrd.img](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/initrd.img)
* [kernel-source.tar.gz](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/kernel-source.tar.gz)
* [NOTICE.xml.gz](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/NOTICE.xml.gz)
* [system.vhdx](https://github.com/Shrey113/android-distribution/releases/download/android-17.0.0-16373615-11/system.vhdx)

## The image lists: release `images`
[`images`](https://github.com/Shrey113/android-distribution/releases/tag/images) always holds the current lists:

| Asset | Read by |
|---|---|
| `images.json` | hosts on the stable channel |
| `images-prerelease.json` | hosts on the pre-release channel |
| `*.json.sig` | Ed25519 signature (hex) the DSA host checks with [`keys/images-list.pub`](keys/images-list.pub) |
| `*.json.ssh-sig` | the same list signed with the SSH release key ([`keys/allowed_signers`](keys/allowed_signers)), which `install-image.ps1` checks |

Each list names every image's files with their URL, size and SHA-256 (DSA list format 1).
Copies of the published lists are kept in [`manifests/images/`](manifests/images/).
