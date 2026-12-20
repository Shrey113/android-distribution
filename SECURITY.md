# Security & Integrity Verification

All release manifests (`images.json`) are signed with an offline ED25519 key and verified against `keys/allowed_signers` (`ssh-keygen -Y verify -n android-release`) before any download URLs or checksums are trusted.

Every downloaded chunk and the final reassembled archive are verified against SHA-256 checksums before extraction.
