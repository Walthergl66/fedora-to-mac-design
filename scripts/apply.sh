#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd)"
state="${XDG_STATE_HOME:-$HOME/.local/state}/fedora-to-mac-design"
config="${XDG_CONFIG_HOME:-$HOME/.config}"

declare -A selected=()
snapshot_only=0
if (($# == 0)); then
  selected=( [controls]=1 [font]=1 [layout]=1 [dock]=1 [theme]=1 [icons]=1 [cursor]=1 )
else
  for arg in "$@"; do
    case "$arg" in
      --controls) selected[controls]=1 ;;
      --font) selected[font]=1 ;;
      --layout) selected[layout]=1 ;;
      --dock) selected[dock]=1 ;;
      --theme) selected[theme]=1 ;;
      --icons) selected[icons]=1 ;;
      --cursor) selected[cursor]=1 ;;
      --all-themes) selected[theme]=1; selected[icons]=1; selected[cursor]=1 ;;
      --snapshot-only) snapshot_only=1 ;;
      *) echo "Opción desconocida: $arg" >&2; exit 2 ;;
    esac
  done
fi
has() { [[ -n "${selected[$1]:-}" ]]; }

mkdir -p "$state" "$config/gtk-3.0" "$config/gtk-4.0"
command -v gsettings >/dev/null || { echo 'Falta gsettings (GNOME).' >&2; exit 1; }
command -v python3 >/dev/null || { echo 'Falta Python 3.' >&2; exit 1; }

# Save the original settings once. The installer app and CLI share this snapshot.
if [[ ! -f "$state/settings.json" ]]; then
  python3 - "$state/settings.json" <<'PY'
import json, subprocess, sys
keys=[('org.gnome.desktop.wm.preferences','button-layout'),('org.gnome.desktop.interface','font-name'),('org.gnome.desktop.interface','document-font-name'),('org.gnome.desktop.interface','monospace-font-name'),('org.gnome.desktop.wm.preferences','titlebar-font'),('org.gnome.desktop.interface','gtk-theme'),('org.gnome.desktop.interface','icon-theme'),('org.gnome.desktop.interface','cursor-theme'),('org.gnome.shell','app-picker-layout'),('org.gnome.shell','enabled-extensions'),('org.gnome.mutter','dynamic-workspaces')]
d={f'{s}|{k}':subprocess.run(['gsettings','get',s,k],check=True,text=True,capture_output=True).stdout.strip() for s,k in keys}
with open(sys.argv[1],'w',encoding='utf-8') as f: json.dump(d,f,indent=2)
PY
  for gtk in gtk-3.0 gtk-4.0; do
    f="$config/$gtk/gtk.css"
    if [[ -f "$f" ]]; then cp -p "$f" "$state/$gtk.css"; else touch "$state/$gtk.css.absent"; fi
  done
  for rel in gtk-4.0/settings.ini gtk-4.0/gtk.gresource; do
    f="$config/$rel"; key="${rel//\//-}"
    if [[ -f "$f" ]]; then cp -p "$f" "$state/$key"; else touch "$state/$key.absent"; fi
  done
  for entry in 'dash-to-dock@micxgx.gmail.com:/org/gnome/shell/extensions/dash-to-dock' 'just-perfection-desktop@just-perfection:/org/gnome/shell/extensions/just-perfection'; do
    uuid="${entry%%:*}"; path="${entry#*:}"
    if [[ -d "$HOME/.local/share/gnome-shell/extensions/$uuid" || -d "/usr/share/gnome-shell/extensions/$uuid" ]]; then dconf dump "$path/" > "$state/$uuid.dconf"; touch "$state/$uuid.present"; fi
  done
fi

if ((snapshot_only)); then
  echo "Copia inicial guardada en $state"
  exit 0
fi

if has font; then
  font_source="$root/../fonts/inter"; font_target="$HOME/.local/share/fonts/codex-inter"
  if [[ -f "$font_source/InterVariable.ttf" && ! -d "$font_target" ]]; then
    mkdir -p "$font_target"
    install -m 0644 "$font_source/InterVariable.ttf" "$font_target/InterVariable.ttf"
    install -m 0644 "$font_source/InterVariable-Italic.ttf" "$font_target/InterVariable-Italic.ttf"
    install -m 0644 "$font_source/LICENSE.txt" "$font_target/LICENSE.txt"
    touch "$state/inter-font-directory-absent"
    fc-cache -f "$font_target" >/dev/null
  fi
  if command -v fc-match >/dev/null && fc-match 'Inter Variable' --format='%{family}' 2>/dev/null | grep -qi 'Inter'; then
    gsettings set org.gnome.desktop.interface font-name 'Inter Variable 11'
    gsettings set org.gnome.desktop.interface document-font-name 'Inter Variable 12'
    gsettings set org.gnome.desktop.wm.preferences titlebar-font 'Inter Variable SemiBold 11'
  fi
fi

if has controls; then
  gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
  for gtk in gtk-3.0 gtk-4.0; do
    f="$config/$gtk/gtk.css"; marker='/* Fedora to Mac Design: inactive window controls */'
    if ! grep -Fq "$marker" "$f" 2>/dev/null; then cat "$root/../styles/$gtk-inactive-controls.css" >> "$f"; fi
  done
fi

if has layout; then
  gsettings set org.gnome.shell app-picker-layout '[]'
  gsettings set org.gnome.mutter dynamic-workspaces true
fi

if has theme; then
  if [[ -d "$HOME/.local/share/themes/WhiteSur-Dark" || -d /usr/share/themes/WhiteSur-Dark ]]; then gsettings set org.gnome.desktop.interface gtk-theme 'WhiteSur-Dark'; fi
fi
if has icons; then
  if [[ -d "$HOME/.local/share/icons/WhiteSur-dark" || -d /usr/share/icons/WhiteSur-dark ]]; then gsettings set org.gnome.desktop.interface icon-theme 'WhiteSur-dark'; fi
fi
if has cursor; then
  if [[ -d "$HOME/.local/share/icons/WhiteSur-cursors" ]]; then gsettings set org.gnome.desktop.interface cursor-theme 'WhiteSur-cursors'; fi
fi

if has dock; then
  for entry in 'dash-to-dock@micxgx.gmail.com:org.gnome.shell.extensions.dash-to-dock' 'just-perfection-desktop@just-perfection:org.gnome.shell.extensions.just-perfection'; do
    uuid="${entry%%:*}"; schema="${entry#*:}"; user_schema="$HOME/.local/share/gnome-shell/extensions/$uuid/schemas"; system_schema="/usr/share/gnome-shell/extensions/$uuid/schemas"
    [[ -d "$user_schema" || -d "$system_schema" ]] || continue
    args=(); if [[ -d "$user_schema" ]]; then args=(--schemadir "$user_schema"); else args=(--schemadir "$system_schema"); fi
    if [[ "$schema" == org.gnome.shell.extensions.dash-to-dock ]]; then
      gsettings "${args[@]}" set "$schema" dock-position 'BOTTOM'
      gsettings "${args[@]}" set "$schema" dock-fixed false
      gsettings "${args[@]}" set "$schema" autohide true
      gsettings "${args[@]}" set "$schema" dash-max-icon-size 48
      python3 - <<'PY'
import ast,subprocess
s='org.gnome.shell';v=ast.literal_eval(subprocess.run(['gsettings','get',s,'enabled-extensions'],check=True,text=True,capture_output=True).stdout.strip());u='dash-to-dock@micxgx.gmail.com'
if u not in v: v.append(u); subprocess.run(['gsettings','set',s,'enabled-extensions',str(v)],check=True)
PY
    else
      gsettings "${args[@]}" set "$schema" activities-button false
      gsettings "${args[@]}" set "$schema" panel-size 28
    fi
  done
fi
echo "Componentes GNOME aplicados: ${*:-todos}. Respaldo: $state"
