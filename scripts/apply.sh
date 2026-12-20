#!/usr/bin/env bash
set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/fedora-to-mac-design"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$state_dir" "$config_dir/gtk-3.0" "$config_dir/gtk-4.0"

if ! command -v gsettings >/dev/null || ! command -v python3 >/dev/null; then
  echo "Se requieren gsettings y Python 3." >&2
  exit 1
fi

if [[ ! -f "$state_dir/settings.json" ]]; then
  python3 - "$state_dir/settings.json" <<'PY'
import json, subprocess, sys
keys = [
    ("org.gnome.desktop.wm.preferences", "button-layout"),
    ("org.gnome.desktop.interface", "font-name"),
    ("org.gnome.desktop.interface", "document-font-name"),
    ("org.gnome.desktop.interface", "monospace-font-name"),
    ("org.gnome.desktop.wm.preferences", "titlebar-font"),
    ("org.gnome.desktop.interface", "gtk-theme"),
    ("org.gnome.desktop.interface", "icon-theme"),
    ("org.gnome.desktop.interface", "cursor-theme"),
    ("org.gnome.shell", "app-picker-layout"),
    ("org.gnome.mutter", "dynamic-workspaces"),
]
data = {}
for schema, key in keys:
    result = subprocess.run(["gsettings", "get", schema, key], check=True, text=True, capture_output=True)
    data[f"{schema}|{key}"] = result.stdout.strip()
with open(sys.argv[1], "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
PY
  for gtk in gtk-3.0 gtk-4.0; do
    file="$config_dir/$gtk/gtk.css"
    if [[ -f "$file" ]]; then cp -p "$file" "$state_dir/$gtk-gtk.css"; else touch "$state_dir/$gtk-gtk.css.was-absent"; fi
  done
  dock_schema="$HOME/.local/share/gnome-shell/extensions/dash-to-dock@micxgx.gmail.com/schemas"
  if [[ -d "$dock_schema" || -d /usr/share/gnome-shell/extensions/dash-to-dock@micxgx.gmail.com/schemas ]] && command -v dconf >/dev/null; then
    dconf dump /org/gnome/shell/extensions/dash-to-dock/ > "$state_dir/dash-to-dock.ini"
    touch "$state_dir/dash-to-dock-backed-up"
  fi
fi

gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
gsettings set org.gnome.shell app-picker-layout '[]'
gsettings set org.gnome.mutter dynamic-workspaces true

if fc-match 'Inter' --format='%{family}' 2>/dev/null | grep -qi 'Inter'; then
  gsettings set org.gnome.desktop.interface font-name 'Inter 11'
  gsettings set org.gnome.desktop.interface document-font-name 'Inter 12'
  gsettings set org.gnome.desktop.wm.preferences titlebar-font 'Inter SemiBold 11'
fi

if [[ -d "$HOME/.local/share/themes/WhiteSur-Dark" || -d /usr/share/themes/WhiteSur-Dark ]]; then
  gsettings set org.gnome.desktop.interface gtk-theme 'WhiteSur-Dark'
fi
if [[ -d "$HOME/.local/share/icons/WhiteSur-dark" || -d /usr/share/icons/WhiteSur-dark ]]; then
  gsettings set org.gnome.desktop.interface icon-theme 'WhiteSur-dark'
fi

for gtk in gtk-3.0 gtk-4.0; do
  file="$config_dir/$gtk/gtk.css"
  marker='/* Fedora to Mac Design: inactive window controls */'
  if ! grep -Fq "$marker" "$file" 2>/dev/null; then
    cat >> "$file" <<'CSS'

/* Fedora to Mac Design: inactive window controls */
windowcontrols > button:backdrop > image,
headerbar button.titlebutton:backdrop > image {
  opacity: 0;
}
CSS
  fi
done

dock_schema="$HOME/.local/share/gnome-shell/extensions/dash-to-dock@micxgx.gmail.com/schemas"
system_dock_schema="/usr/share/gnome-shell/extensions/dash-to-dock@micxgx.gmail.com/schemas"
if [[ -d "$dock_schema" || -d "$system_dock_schema" ]]; then
  schema_args=()
  if [[ -d "$dock_schema" ]]; then schema_args=(--schemadir "$dock_schema"); elif [[ -d "$system_dock_schema" ]]; then schema_args=(--schemadir "$system_dock_schema"); fi
  gsettings "${schema_args[@]}" set org.gnome.shell.extensions.dash-to-dock dock-position 'BOTTOM'
  gsettings "${schema_args[@]}" set org.gnome.shell.extensions.dash-to-dock dock-fixed false
  gsettings "${schema_args[@]}" set org.gnome.shell.extensions.dash-to-dock autohide true
  gsettings "${schema_args[@]}" set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size 48
fi

echo "Estilo aplicado. Copia inicial: $state_dir"
