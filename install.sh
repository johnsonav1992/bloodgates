#!/bin/sh
set -eu

REPO="johnsonav1992/bloodgates"
BIN_DIR="${BLOODGATES_BIN_DIR:-$HOME/.local/bin}"

detect_target() {
  case "$(uname -sm)" in
    "Darwin arm64") echo "macos-arm64" ;;
    "Linux x86_64") echo "linux-x86_64" ;;
    *)
      echo "bloodgates-install: unsupported platform $(uname -sm) (build from source with 'blood build')" >&2
      exit 1
      ;;
  esac
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

TARGET="$(detect_target)"
TAG="${BLOODGATES_VERSION:-}"
if [ -z "$TAG" ]; then
  EFF_URL="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest")"
  TAG="${EFF_URL##*/}"
fi

ARCHIVE="bloodgates-${TAG}-${TARGET}.tar.gz"
BASE_URL="https://github.com/$REPO/releases/download/$TAG"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading bloodgates $TAG ($TARGET)..."
curl -fsSL "$BASE_URL/$ARCHIVE" -o "$TMP_DIR/$ARCHIVE"
curl -fsSL "$BASE_URL/SHA256SUMS.txt" -o "$TMP_DIR/SHA256SUMS.txt"

EXPECTED="$(grep "  $ARCHIVE\$" "$TMP_DIR/SHA256SUMS.txt" | awk '{print $1}')"
ACTUAL="$(sha256_file "$TMP_DIR/$ARCHIVE")"
if [ -z "$EXPECTED" ] || [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "bloodgates-install: SHA-256 verification failed for $ARCHIVE" >&2
  exit 1
fi

tar -xzf "$TMP_DIR/$ARCHIVE" -C "$TMP_DIR"
mkdir -p "$BIN_DIR"
install -m 0755 "$TMP_DIR/bloodgates" "$BIN_DIR/bloodgates"

echo "Installed bloodgates $TAG to $BIN_DIR/bloodgates"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Add to your PATH: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac
