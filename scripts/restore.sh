#!/usr/bin/env bash
set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/fedora-to-mac-design"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
settings="$state_dir/settings.json"
if [[ ! -f "$settings" ]]; then
  echo "No se encontró copia inicial: $settings" >&2
  exit 1
fi

python3 - "$settings" <<'PY'
import json, subprocess, sys
with open(sys.argv[1], encoding="utf-8") as f:
    values = json.load(f)
for identity, value in values.items():
    schema, key = identity.split("|", 1)
    subprocess.run(["gsettings", "set", schema, key, value], check=True)
PY

for gtk in gtk-3.0 gtk-4.0; do
  file="$config_dir/$gtk/gtk.css"
  saved="$state_dir/$gtk-gtk.css"
  if [[ -f "$saved" ]]; then
    cp -p "$saved" "$file"
  elif [[ -f "$state_dir/$gtk-gtk.css.was-absent" ]]; then
    rm -f "$file"
  fi
done

if [[ -f "$state_dir/dash-to-dock-backed-up" ]] && command -v dconf >/dev/null; then
  dconf load /org/gnome/shell/extensions/dash-to-dock/ < "$state_dir/dash-to-dock.ini"
fi

echo "Se restauraron los ajustes guardados en $state_dir. Reinicia las aplicaciones."
