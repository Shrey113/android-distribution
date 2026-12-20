# Security & Integrity Verification

Two signatures cover every image list in the [`images`](https://github.com/Shrey113/android-distribution/releases/tag/images) release:

| Signature | Key | Checked by |
|---|---|---|
| `<list>.sig`: Ed25519 over the list's exact bytes, in hexadecimal | [`keys/images-list.pub`](keys/images-list.pub) (32 bytes hex, DSA `update.trusted_keys`) | the DSA host before it reads the list |
| `<list>.ssh-sig`: `ssh-keygen -Y sign -n android-release` | [`keys/allowed_signers`](keys/allowed_signers) (`android-build-server`) | `scripts/install-image.ps1`, or by hand |

Check a list by hand:
```powershell
cmd /c "ssh-keygen -Y verify -f keys\allowed_signers -I android-build-server -n android-release -s images-prerelease.json.ssh-sig < images-prerelease.json"
```

The list gives the size and SHA-256 of every file of every image, and nothing is used before the
list's signature passes. Inside each image:
- `image.json` gives the SHA-256 of the files the VM boots from.
- `image.json.sig` and the image's vbmeta are signed with the image's own AVB key, which the host's verified boot checks.

The private keys (list, SSH release and AVB/APK signing keys) are never published.
