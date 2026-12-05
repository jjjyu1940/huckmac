#!/bin/bash
set -Eeuo pipefail

SOURCE="${1:-}"
OUTDIR="${2:-dist}"
EXPECTED_SHA256="${EXPECTED_SHA256:-}"

fail() {
  echo "::error::$*"
  exit 1
}

[[ -n "$SOURCE" && -f "$SOURCE" ]] || fail "Source image not found: $SOURCE"
mkdir -p "$OUTDIR"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/sl-build.XXXXXX")"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

echo "== Snow Leopard 10.6 image builder =="
echo "Input: $(basename "$SOURCE")"

case "$SOURCE" in
  *.dmg|*.DMG|*.cdr|*.CDR|*.iso|*.ISO) ;;
  *) fail "Supported inputs: full DVD .dmg, .cdr, or .iso" ;;
esac

# Optional integrity check. Set INSTALLER_SHA256 as a repository secret.
if [[ -n "$EXPECTED_SHA256" ]]; then
  ACTUAL="$(shasum -a 256 "$SOURCE" | awk '{print $1}')"
  [[ "${ACTUAL,,}" == "${EXPECTED_SHA256,,}" ]] || fail "SHA-256 mismatch"
  echo "SHA-256 matches."
fi

/usr/bin/hdiutil imageinfo "$SOURCE" >/dev/null 2>&1 || fail "Input is not a readable Apple disk image."
/usr/bin/hdiutil verify "$SOURCE" || fail "Disk image verification failed."

FINAL="$OUTDIR/ASUS-K42J-Snow-Leopard-10.6.iso"
rm -f "$FINAL"

case "$SOURCE" in
  *.iso|*.ISO)
    cp "$SOURCE" "$FINAL"
    ;;
  *.dmg|*.DMG|*.cdr|*.CDR)
    PREFIX="$WORK/SnowLeopard"
    /usr/bin/hdiutil convert "$SOURCE" -format UDTO -o "$PREFIX"
    CREATED="${PREFIX}.cdr"
    [[ -s "$CREATED" ]] || fail "hdiutil did not create the expected .cdr image"
    mv "$CREATED" "$FINAL"
    ;;
esac

[[ -s "$FINAL" ]] || fail "ISO output is missing or empty."
/usr/bin/hdiutil imageinfo "$FINAL" >/dev/null 2>&1 || fail "Output image cannot be read."
/usr/bin/hdiutil verify "$FINAL" || fail "Output image verification failed."

echo "== Build complete =="
echo "Output: $FINAL"
echo "Size: $(du -h "$FINAL" | awk '{print $1}')"
echo "SHA-256: $(shasum -a 256 "$FINAL" | awk '{print $1}')"
echo
echo "Note: this preserves the supplied installer image. It does not inject a PC bootloader,"
echo "patch macOS, or add model-specific graphics drivers."
