#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
RELENG="/usr/share/archiso/configs/releng"
if [[ ! -d "$RELENG" ]]; then
  echo "Archiso releng profile not found. Install the archiso package first." >&2
  exit 1
fi
cp -a "$RELENG/." "$PROFILE/"
# Keep the complete, maintained Archiso boot configuration and add Joynexa packages.
cat "$ROOT/packages.x86_64" >> "$PROFILE/packages.x86_64"
# Overlay Joynexa live-session files on top of the official releng profile.
if [[ -d "$ROOT/airootfs" ]]; then
  cp -a "$ROOT/airootfs/." "$PROFILE/airootfs/"
fi
sed -i 's/^iso_name=.*/iso_name="joynexa-console"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_label=.*/iso_label="JOYNEXA_$(date +%Y%m)"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_publisher=.*/iso_publisher="Joynexa"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_application=.*/iso_application="Joynexa Console live environment"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_version=.*/iso_version="0.2.0"/' "$PROFILE/profiledef.sh"
mkdir -p "$1" "$2"
mkarchiso -v -w "$1" -o "$2" "$PROFILE"
