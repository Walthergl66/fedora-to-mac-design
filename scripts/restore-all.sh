#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd)"
"$root/restore-apps.sh"
"$root/versioned-app-patches.sh" restore
"$root/restore.sh"
"$root/restore-theme-assets.sh"
