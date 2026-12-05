#!/usr/bin/env python3
"""
Simplified GitHub Release Notes Generator for Wmimo.
"""

import sys
import os
import hashlib


def compute_sha256(filepath):
    sha = hashlib.sha256()
    with open(filepath, "rb") as f:
        while chunk := f.read(65536):
            sha.update(chunk)
    return sha.hexdigest()


def main():
    if len(sys.argv) < 5:
        print("Usage: generate_release_notes.py <tag> <repo> <assets_dir> <output_file> [build_number]")
        sys.exit(1)

    tag = sys.argv[1].strip()
    if not tag.startswith("v"):
        tag = "v" + tag
    assets_dir = sys.argv[3].strip()
    output_file = sys.argv[4].strip()

    checksums = []
    if os.path.exists(assets_dir):
        for fname in sorted(os.listdir(assets_dir)):
            fpath = os.path.join(assets_dir, fname)
            if not os.path.isfile(fpath) or fname.startswith(".") or fname == "SHA256SUMS.txt":
                continue
            checksums.append(f"{compute_sha256(fpath)}  {fname}")

    checksum_block = "\n".join(checksums) if checksums else "See attached SHA256SUMS.txt"

    markdown = f"""## Download Guide

- **Windows**: `x64` and `arm64` builds available — choose `Setup.exe` (installer) or `.zip` (portable)
- **Android**: `arm64-v8a` (recommended for most devices), `armeabi-v7a`, `x86_64`, and `universal`
- **macOS**: `universal.dmg` / `.zip` (universal binary for Apple Silicon `arm64` and Intel `x64`; if blocked by Gatekeeper, run `sudo xattr -rd com.apple.quarantine /Applications/Wmimo.app`)
- **Linux**: `x64` and `arm64` builds available in `.AppImage` / `.deb` / `.rpm` / `.pkg.tar.zst` / `.tar.gz`
- **iOS**: `universal.ipa` (`arm64`, installable via TrollStore / AltStore)

<details>
<summary>SHA-256 Checksums</summary>

```text
{checksum_block}
```

</details>
"""

    with open(output_file, "w", encoding="utf-8") as f:
        f.write(markdown)

    print(f"Successfully generated simplified release notes at {output_file}")


if __name__ == "__main__":
    main()
