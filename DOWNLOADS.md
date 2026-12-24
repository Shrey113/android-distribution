# Downloads

Everything is in the [releases](https://github.com/Shrey113/android-distribution/releases) of this repository. The files are never committed to Git.

## The engine: release `engine`
This release always holds the newest engine.

| File | What it is |
|---|---|
| `hyper_v_android_engine.zip` | The engine: `dsa.exe`, `dsa-hostd.exe`, `dsa-wm.exe`, `dsa-gfx.exe` and `dsa-app-window.exe` |
| `engine.json` | Its version, when it was built, and the size and SHA-256 of the zip and of each program |

## The images: releases `android-<version>`
Each image has a release of its own, titled like "Android 17 with ADB Device Manager system v2.1.1".

| File | What it is | In the signed list |
|---|---|---|
| `system.vhdx` | System disk, read-only: the Android system, vendor and boot partitions | Yes |
| `data.vhdx` | Empty template of the user's data disk | Yes |
| `initrd.img` | Ramdisks | Yes |
| `bzImage` | Linux kernel | Yes |
| `image.json` | Version, kernel command line, and the SHA-256 of every boot file | Yes |
| `image.json.sig` | `image.json` signed with the image's AVB key | Yes |
| `NOTICE.xml.gz` | License notices of everything in the image | Yes |
| `arm-translation.zip` | Lets ARM64 apps run (Digitalis, Apache-2.0) | No, `image.json` has its SHA-256 |
| `kernel-source.tar.gz` | Complete source of `bzImage` (GPL-2.0) | No |

## What is newest: release `images`
| File | What it is |
|---|---|
| [`version.json`](https://github.com/Shrey113/android-distribution/releases/download/images/version.json) | The newest image of each Android version, in plain words |
| [`images.json`](https://github.com/Shrey113/android-distribution/releases/download/images/images.json) | The signed list of the stable images: every file's address, size and SHA-256 |
| [`images-prerelease.json`](https://github.com/Shrey113/android-distribution/releases/download/images/images-prerelease.json) | The same with the pre-releases |
| `*.json.sig` | Ed25519 signature of a list, which the engine checks with [`keys/images-list.pub`](keys/images-list.pub) |
| `*.json.ssh-sig` | SSH signature of a list, which `install-image.ps1` checks with [`keys/allowed_signers`](keys/allowed_signers) |

ADB Device Manager shows what `version.json` names. The engine installs an update only from the signed list.
