#!/usr/bin/env bash
set -euo pipefail

mode="${1:-}"
if [[ "$mode" != apply && "$mode" != restore ]]; then
  echo "Uso: $0 apply|restore" >&2
  exit 2
fi

# ASAR files stay on the local machine. They are proprietary app bundles and
# are intentionally excluded from this repository. Override this path if the
# original local backup directory is elsewhere.
assets="${MAC_STYLE_LEGACY_ASSETS:-$HOME/.local/share/respaldo-botones-ventanas}"
hash_file() { sha256sum "$1" | cut -d' ' -f1; }
install_if_hash() {
  local source="$1" dest="$2" expected="$3" current
  [[ -f "$source" && -f "$dest" ]] || return 1
  current="$(hash_file "$dest")"
  [[ "$current" == "$expected" ]] || return 1
  pkexec /usr/bin/install -m 0644 "$source" "$dest"
}

chatgpt_path=/usr/lib/chatgpt/resources/app.asar
chatgpt_stock=0efe834c7d3d5befc3982b9334c54fe81cd73576d02142e574f028a45f564b37
chatgpt_style=614517dd9637e5065b24b93c3c91cb707e3060d447a88e2fd6cfc21edbdae28d
if [[ "$(rpm -q --qf '%{VERSION}' chatgpt 2>/dev/null || true)" == 26.1215.40051 ]]; then
  current="$(hash_file "$chatgpt_path" 2>/dev/null || true)"
  if [[ "$mode" == apply && "$current" == "$chatgpt_stock" ]]; then
    install_if_hash "$assets/chatgpt-original/app-modificado.asar" "$chatgpt_path" "$chatgpt_stock" || echo 'ChatGPT: falta el respaldo/parche local; omitido.' >&2
  elif [[ "$mode" == restore && "$current" == "$chatgpt_style" ]]; then
    install_if_hash "$assets/chatgpt-original/app-original.asar" "$chatgpt_path" "$chatgpt_style" || echo 'ChatGPT: falta el respaldo original local; omitido.' >&2
  elif [[ "$current" == "$chatgpt_style" && "$mode" == apply ]]; then
    echo 'ChatGPT: ya tiene el estilo.'
  elif [[ "$current" == "$chatgpt_stock" && "$mode" == restore ]]; then
    echo 'ChatGPT: ya está restaurado.'
  else
    echo 'ChatGPT: versión o archivo cambió; omitido por seguridad.' >&2
  fi
else
  echo 'ChatGPT: versión distinta; omitido.'
fi

docker_path=/opt/docker-desktop/resources/app.asar
docker_stock=43ea7ab6edd89bb32aca9f7130c5384b5b2175bffd1e7b502168e2afad13aedd
docker_style=1c0884891ca74272067e6a495edde740dcc85fd90b8ec29a73382e6abe5065c8
if rpm -q docker-desktop 2>/dev/null | rg -q '4\.103\.0-249122'; then
  current="$(hash_file "$docker_path" 2>/dev/null || true)"
  if [[ "$mode" == apply && "$current" == "$docker_stock" ]]; then
    install_if_hash "$assets/docker-4.103.0/app-modificado.asar" "$docker_path" "$docker_stock" || echo 'Docker Desktop: falta el parche local; omitido.' >&2
  elif [[ "$mode" == restore && "$current" == "$docker_style" ]]; then
    install_if_hash "$assets/docker-4.103.0/app-original.asar" "$docker_path" "$docker_style" || echo 'Docker Desktop: falta el respaldo original local; omitido.' >&2
  elif [[ "$current" == "$docker_style" && "$mode" == apply ]]; then
    echo 'Docker Desktop: ya tiene el estilo.'
  elif [[ "$current" == "$docker_stock" && "$mode" == restore ]]; then
    echo 'Docker Desktop: ya está restaurado.'
  else
    echo 'Docker Desktop: archivo cambió; omitido por seguridad.' >&2
  fi
else
  echo 'Docker Desktop: versión distinta; omitido.'
fi

discord_commit=a84f064b1806b656942b1b5f9b3a0edeeb12b08fa49418c54d7e04678c1faaf2
discord_stock=97d8d9a98ca939c592ce6595943b9e26b662e5303d3f1b425cbf923cd6ee16ef
discord_style=2ad0b6738eeda7d333037968d692f0ecfb46450b41bc4416f70bc4a50b9cef2c
if command -v flatpak >/dev/null && [[ "$(flatpak info --show-commit com.discordapp.Discord 2>/dev/null || true)" == "$discord_commit" ]]; then
  app_path="$(flatpak info --show-location com.discordapp.Discord)"
  discord_path="$app_path/files/discord/modules/discord_desktop_core/core.asar"
  current="$(hash_file "$discord_path" 2>/dev/null || true)"
  if [[ "$mode" == apply && "$current" == "$discord_stock" ]]; then
    install_if_hash "$assets/discord-original/core-test-packed.asar" "$discord_path" "$discord_stock" || echo 'Discord: falta el parche local; omitido.' >&2
  elif [[ "$mode" == restore && "$current" == "$discord_style" ]]; then
    install_if_hash "$assets/discord-original/core-original.asar" "$discord_path" "$discord_style" || echo 'Discord: falta el respaldo original local; omitido.' >&2
  elif [[ "$current" == "$discord_style" && "$mode" == apply ]]; then
    echo 'Discord: ya tiene el estilo.'
  elif [[ "$current" == "$discord_stock" && "$mode" == restore ]]; then
    echo 'Discord: ya está restaurado.'
  else
    echo 'Discord: archivo cambió; omitido por seguridad.' >&2
  fi
else
  echo 'Discord: versión distinta o no instalada; omitido.'
fi
