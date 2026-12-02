#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Builds upstream MetaCubeX/mihomo from source for Android using Go + Android NDK,
# placing output binaries into android/app/src/main/jniLibs/<abi>/libwmimoService.so.

set -euo pipefail

MIHOMO_SRC=""
TARGET_ABI="all"
MIHOMO_VERSION="v1.19.34"
NDK_DIR="${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}"
API_LEVEL="26"

usage() {
  cat << 'EOF'
Usage: tool/build_mihomo_android.sh --mihomo-src <path> [options]

Options:
  --mihomo-src <path>   Path to upstream MetaCubeX/mihomo source checkout (required)
  --abi <abi>           arm64-v8a | armeabi-v7a | x86_64 | all (default: all)
  --version <tag>       Mihomo version string embedded at link time (default: v1.19.34)
  --ndk <path>          Path to Android NDK (default: $ANDROID_NDK_HOME or $ANDROID_NDK_ROOT)
  --api <level>         Android API level for NDK clang target (default: 26)
  -h, --help            Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mihomo-src)
      MIHOMO_SRC="${2:-}"
      shift 2
      ;;
    --abi)
      TARGET_ABI="${2:-}"
      shift 2
      ;;
    --version)
      MIHOMO_VERSION="${2:-}"
      shift 2
      ;;
    --ndk)
      NDK_DIR="${2:-}"
      shift 2
      ;;
    --api)
      API_LEVEL="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$MIHOMO_SRC" || ! -d "$MIHOMO_SRC" ]]; then
  echo "Error: --mihomo-src must point to an existing Mihomo source directory." >&2
  exit 1
fi

if [[ -z "$NDK_DIR" || ! -d "$NDK_DIR" ]]; then
  echo "Error: Android NDK directory not found. Pass --ndk or set ANDROID_NDK_HOME." >&2
  exit 1
fi

if ! command -v go >/dev/null 2>&1; then
  echo "Error: 'go' toolchain not found in PATH." >&2
  exit 1
fi

HOST_OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
HOST_ARCH="$(uname -m)"
case "${HOST_OS}-${HOST_ARCH}" in
  linux-x86_64) HOST_TAG="linux-x86_64" ;;
  linux-aarch64) HOST_TAG="linux-aarch64" ;;
  darwin-arm64|darwin-x86_64)
    if [[ -d "$NDK_DIR/toolchains/llvm/prebuilt/darwin-arm64" ]]; then
      HOST_TAG="darwin-arm64"
    else
      HOST_TAG="darwin-x86_64"
    fi
    ;;
  *)
    HOST_TAG="linux-x86_64"
    ;;
esac

TOOLCHAIN="$NDK_DIR/toolchains/llvm/prebuilt/$HOST_TAG/bin"
if [[ ! -d "$TOOLCHAIN" ]]; then
  echo "Error: NDK LLVM toolchain directory not found at $TOOLCHAIN" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
JNILIBS_DIR="$ROOT_DIR/android/app/src/main/jniLibs"

build_for_abi() {
  local abi="$1"
  local goarch=""
  local goarm=""
  local goarm64=""
  local cc=""
  local out_file="$JNILIBS_DIR/$abi/libwmimoService.so"

  case "$abi" in
    arm64-v8a)
      goarch="arm64"
      goarm64="v8.0"
      cc="$TOOLCHAIN/aarch64-linux-android${API_LEVEL}-clang"
      ;;
    armeabi-v7a)
      goarch="arm"
      goarm="7"
      cc="$TOOLCHAIN/armv7a-linux-androideabi${API_LEVEL}-clang"
      ;;
    x86_64)
      goarch="amd64"
      cc="$TOOLCHAIN/x86_64-linux-android${API_LEVEL}-clang"
      ;;
    *)
      echo "Error: Unsupported ABI '$abi'" >&2
      exit 1
      ;;
  esac

  if [[ ! -x "$cc" ]]; then
    echo "Error: NDK clang compiler not found or not executable: $cc" >&2
    exit 1
  fi

  mkdir -p "$JNILIBS_DIR/$abi"
  echo "Building Mihomo $MIHOMO_VERSION for $abi (GOARCH=$goarch, CC=$(basename "$cc"))..."

  (
    cd "$MIHOMO_SRC"
    export CGO_ENABLED=1
    export GOOS=android
    export GOARCH="$goarch"
    export CC="$cc"
    export CXX="${cc}++"
    if [[ -n "$goarm" ]]; then
      export GOARM="$goarm"
    else
      unset GOARM || true
    fi
    if [[ -n "$goarm64" ]]; then
      export GOARM64="$goarm64"
    else
      unset GOARM64 || true
    fi

    go build \
      -trimpath \
      -buildvcs=false \
      -tags with_gvisor \
      -ldflags "-X github.com/metacubex/mihomo/constant.Version=${MIHOMO_VERSION} -X github.com/metacubex/mihomo/constant.BuildTime=1970-01-01T00:00:00Z -s -w -buildid=" \
      -o "$out_file" \
      .
  )

  chmod 0755 "$out_file"
  echo "Built: $out_file"
}

case "$TARGET_ABI" in
  all)
    build_for_abi "arm64-v8a"
    build_for_abi "armeabi-v7a"
    build_for_abi "x86_64"
    ;;
  arm64-v8a|armeabi-v7a|x86_64)
    build_for_abi "$TARGET_ABI"
    ;;
  *)
    echo "Error: Invalid --abi '$TARGET_ABI'" >&2
    exit 1
    ;;
esac

echo "Mihomo Android core build finished."
