#!/bin/bash
set -Eeuo pipefail
OUTDIR="${1:-dist}"
mkdir -p "$OUTDIR"
REPORT="$OUTDIR/BUILD-REPORT.txt"
{
  echo "ASUS K42J — Mac OS X 10.6 installer image build report"
  echo "Build UTC: $(date -u '+%Y-%m-%d %H:%M:%S')"
  echo "Target GPU profile: ATI Mobility Radeon HD 5470"
  echo "Expected PCI vendor/device (profile only): 1002:68E0"
  echo "Framebuffer candidate from historical reports: Eulemur"
  echo
  echo "IMPORTANT:"
  echo "- The PCI ID and framebuffer are a starting hypothesis, not machine verification."
  echo "- This build preserves the supplied Apple installer image."
  echo "- No third-party kext, bootloader, framebuffer patch, or device-ID injection is applied."
  echo "- Snow Leopard 10.6.8-era reports exist for some HD 5470 configurations;"
  echo "  display connectors and subsystem IDs can differ between laptop variants."
  echo "- The ISO is not guaranteed to boot on a PC or provide QE/CI acceleration."
  echo
  echo "ISO files:"
  find "$OUTDIR" -maxdepth 1 -type f -name '*.iso' -exec shasum -a 256 {} \;
} > "$REPORT"
cat "$REPORT"
