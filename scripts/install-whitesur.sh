#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd)"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/fedora-to-mac-design/upstream"
refresh=0
gtk=0; icons=0; cursor=0
if (($# == 0)); then gtk=1; icons=1; cursor=1; fi
while (($#)); do
  case "$1" in
    --gtk) gtk=1 ;;
    --icons) icons=1 ;;
    --cursor) cursor=1 ;;
    --all) gtk=1; icons=1; cursor=1 ;;
    --refresh) refresh=1 ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
  shift
done
((gtk || icons || cursor)) || { echo 'Selecciona --gtk, --icons o --cursor.' >&2; exit 2; }
command -v git >/dev/null || { echo 'Necesitas git para descargar los temas.' >&2; exit 1; }

# Capture the theme files before upstream installers replace them.
python3 "$root/theme-assets.py" snapshot
"$root/apply.sh" --snapshot-only

clone_or_use() {
  local url="$1" name="$2" dest="$cache/$name" current
  mkdir -p "$cache"
  if [[ -d "$dest/.git" ]]; then
    current="$(git -C "$dest" remote get-url origin)"
    [[ "$current" == "$url" ]] || { echo "Origen inesperado en $dest" >&2; return 1; }
    if ((refresh)); then git -C "$dest" pull --ff-only >&2; fi
  else
    [[ ! -e "$dest" ]] || { echo "Existe una carpeta ajena en $dest; muévela antes de continuar." >&2; return 1; }
    git clone --depth 1 "$url" "$dest" >&2
  fi
  printf '%s' "$dest"
}

theme_dir="$HOME/.local/share/themes"
icon_dir="$HOME/.local/share/icons"
if ((gtk)); then
  repo="$(clone_or_use https://github.com/vinceliuice/WhiteSur-gtk-theme.git WhiteSur-gtk-theme)"
  "$repo/install.sh" --silent-mode --dest "$theme_dir" --color dark --opacity normal --libadwaita
  "$root/apply.sh" --theme
fi
if ((icons)); then
  repo="$(clone_or_use https://github.com/vinceliuice/WhiteSur-icon-theme.git WhiteSur-icon-theme)"
  "$repo/install.sh" --dest "$icon_dir" --theme default
  "$root/apply.sh" --icons
fi
if ((cursor)); then
  repo="$(clone_or_use https://github.com/vinceliuice/WhiteSur-cursors.git WhiteSur-cursors)"
  "$repo/install.sh"
  "$root/apply.sh" --cursor
fi
echo 'Temas WhiteSur instalados y activados. Para aplicar también las apps, ejecuta apply-all.sh.'
