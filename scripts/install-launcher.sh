#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")/.." && pwd)"
dest="${XDG_DATA_HOME:-$HOME/.local/share}/applications/fedora-to-mac-design.desktop"
mkdir -p "$(dirname -- "$dest")"
cat > "$dest" <<EOF
[Desktop Entry]
Type=Application
Name=Fedora to Mac Design
Comment=Instala y activa el estilo visual de Fedora to Mac Design
Exec=$root/scripts/run-installer.sh
Icon=$root/assets/app-icon.svg
Terminal=false
Categories=Settings;DesktopSettings;Utility;
StartupNotify=true
EOF
chmod 0644 "$dest"
if command -v update-desktop-database >/dev/null; then update-desktop-database "$(dirname -- "$dest")" >/dev/null 2>&1 || true; fi
echo "Acceso añadido al menú de aplicaciones: $dest"
