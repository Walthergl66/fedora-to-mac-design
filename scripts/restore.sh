#!/usr/bin/env bash
set -euo pipefail
state="${XDG_STATE_HOME:-$HOME/.local/state}/fedora-to-mac-design"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
[[ -f "$state/settings.json" ]] || { echo "No existe respaldo: $state/settings.json" >&2; exit 1; }
python3 - "$state/settings.json" <<'PY'
import json,subprocess,sys
for ident,value in json.load(open(sys.argv[1],encoding='utf-8')).items():
 s,k=ident.split('|',1);subprocess.run(['gsettings','set',s,k,value],check=True)
PY
for gtk in gtk-3.0 gtk-4.0; do
  if [[ -f "$state/$gtk.css" ]]; then cp -p "$state/$gtk.css" "$config/$gtk/gtk.css"; elif [[ -f "$state/$gtk.css.absent" ]]; then rm -f "$config/$gtk/gtk.css"; fi
done
if [[ -f "$state/inter-font-directory-absent" ]]; then
  python3 - "$HOME/.local/share/fonts/codex-inter" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
for name in ('InterVariable.ttf','InterVariable-Italic.ttf','LICENSE.txt'):
    (p/name).unlink(missing_ok=True)
try: p.rmdir()
except OSError: pass
PY
  fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
fi
for entry in 'dash-to-dock@micxgx.gmail.com:/org/gnome/shell/extensions/dash-to-dock' 'just-perfection-desktop@just-perfection:/org/gnome/shell/extensions/just-perfection'; do
  uuid="${entry%%:*}"; path="${entry#*:}"
  if [[ -f "$state/$uuid.present" ]]; then dconf load "$path/" < "$state/$uuid.dconf"; fi
done
echo 'Ajustes de GNOME/GTK restaurados. Reinicia GNOME y las aplicaciones.'
