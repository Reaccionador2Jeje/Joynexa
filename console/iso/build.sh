#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT="$(cd -- "$ROOT/.." && pwd)"
WORK="${1:?Usage: build.sh WORK_DIRECTORY OUTPUT_DIRECTORY}"
OUT="${2:?Usage: build.sh WORK_DIRECTORY OUTPUT_DIRECTORY}"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
RELENG="/usr/share/archiso/configs/releng"
if [[ ! -d "$RELENG" ]]; then
  echo "Archiso releng profile not found. Install the archiso package first." >&2
  exit 1
fi
cp -a "$RELENG/." "$PROFILE/"
cat "$ROOT/packages.x86_64" >> "$PROFILE/packages.x86_64"
cp -a "$ROOT/airootfs/." "$PROFILE/airootfs/"
# Install the actual Joynexa Python application into the live filesystem.
install -d "$PROFILE/airootfs/usr/local/lib/joynexa-console/src"
cp -a "$PROJECT/src/joynexa_console" "$PROFILE/airootfs/usr/local/lib/joynexa-console/src/"
cp -a "$PROJECT/data" "$PROFILE/airootfs/usr/local/lib/joynexa-console/"
install -d "$PROFILE/airootfs/usr/local/bin"
cat > "$PROFILE/airootfs/usr/local/bin/joynexa-console" <<'WRAPPER'
#!/usr/bin/env bash
export PYTHONPATH="/usr/local/lib/joynexa-console/src${PYTHONPATH:+:$PYTHONPATH}"
exec /usr/bin/python -m joynexa_console.cli "$@"
WRAPPER
chmod 0755 "$PROFILE/airootfs/usr/local/bin/joynexa-console"
sed -i 's/^iso_name=.*/iso_name="joynexa-console"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_publisher=.*/iso_publisher="Joynexa"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_application=.*/iso_application="Joynexa Console live environment"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_version=.*/iso_version="0.2.0"/' "$PROFILE/profiledef.sh"
mkdir -p "$WORK" "$OUT"
mkarchiso -v -w "$WORK" -o "$OUT" "$PROFILE"
