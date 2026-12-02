#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Prepares a clean, binary-free Wmimo source tree for F-Droid reproducible builds.
# - Replaces JitPack / self-install plugins (flutter_js, app_installer) with pure-Dart FOSS stubs.
# - Strips prebuilt binaries, keystores, and unused desktop/Apple native bundles.
# - Optionally strips ASN.mmdb (--strip-asn) to shrink APK size if requested.

set -euo pipefail

STRIP_ASN=false
for arg in "$@"; do
  case "$arg" in
    --strip-asn)
      STRIP_ASN=true
      ;;
    -h|--help)
      echo "Usage: $0 [--strip-asn]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT_DIR"

echo "[1/4] Updating pubspec.yaml dependency_overrides for F-Droid FOSS stubs..."
python3 - "$STRIP_ASN" << 'PY'
import pathlib
import re
import sys

strip_asn = sys.argv[1].lower() == "true"
pubspec_path = pathlib.Path("pubspec.yaml")
text = pubspec_path.read_text(encoding="utf-8")

# Preserve original line ending style
newline = "\r\n" if "\r\n" in text else "\n"
lines = text.splitlines()

# Remove existing flutter_js or app_installer override blocks if script is re-run
def strip_override(lines_in, pkg_name):
    out = []
    in_dep_overrides = False
    skipping_pkg = False
    for line in lines_in:
        stripped = line.strip()
        if line and not line.startswith(" ") and not line.startswith("#"):
            in_dep_overrides = (stripped == "dependency_overrides:")
            skipping_pkg = False
        elif in_dep_overrides:
            # Top-level key under dependency_overrides has 2 spaces indent
            if re.match(r"^  [A-Za-z0-9_]+:", line):
                key = stripped.split(":", 1)[0]
                if key == pkg_name:
                    skipping_pkg = True
                    continue
                else:
                    skipping_pkg = False
            elif skipping_pkg:
                if line.startswith("    ") or stripped == "":
                    continue
                skipping_pkg = False
        out.append(line)
    return out

lines = strip_override(lines, "flutter_js")
lines = strip_override(lines, "app_installer")

stub_block = [
    "  flutter_js:",
    "    path: third_party/flutter_js_fdroid_stub",
    "  app_installer:",
    "    path: third_party/app_installer_fdroid_stub",
]

new_lines = []
inserted = False
for line in lines:
    new_lines.append(line)
    if not inserted and line.strip() == "dependency_overrides:":
        new_lines.extend(stub_block)
        inserted = True

if not inserted:
    # Append dependency_overrides section if absent
    new_lines.append("dependency_overrides:")
    new_lines.extend(stub_block)

if strip_asn:
    filtered = []
    skip_asn_platforms = False
    for line in new_lines:
        if "assets/datas/ASN.mmdb" in line:
            skip_asn_platforms = True
            continue
        if skip_asn_platforms:
            if line.strip().startswith("platforms:"):
                skip_asn_platforms = False
                continue
            skip_asn_platforms = False
        filtered.append(line)
    new_lines = filtered

result = newline.join(new_lines) + (newline if text.endswith(("\n", "\r\n")) else "")
pubspec_path.write_text(result, encoding="utf-8")
PY

echo "[2/4] Removing non-FOSS / unused prebuilt binaries and keystores..."
rm -f android/app/wmimo.release.keystore android/key.properties
rm -rf bind/apple bind/windows android/libclash
find android/app/src/main/jniLibs -type f -name '*.so' -delete 2>/dev/null || true

if [ "$STRIP_ASN" = true ]; then
  echo "[2b/4] Stripping assets/datas/ASN.mmdb (--strip-asn enabled)..."
  rm -f assets/datas/ASN.mmdb
fi

echo "[3/4] Removing unused :libclash AAR module from android/settings.gradle.kts..."
python3 - << 'PY'
import pathlib

settings_path = pathlib.Path("android/settings.gradle.kts")
text = settings_path.read_text(encoding="utf-8")
newline = "\r\n" if "\r\n" in text else "\n"
kept = [
    line for line in text.splitlines()
    if line.strip() != 'include(":libclash")' and line.strip() != "include(':libclash')"
]
settings_path.write_text(newline.join(kept) + newline, encoding="utf-8")
PY

echo "[4/4] F-Droid source tree preparation complete."
echo "Next steps: build Mihomo via tool/build_mihomo_android.sh, then run:"
echo "  flutter build apk --release --flavor fdroid --dart-define=FDROID=true --split-per-abi"
