#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd)"
"$root/apply.sh"
"$root/apply-apps.sh"
"$root/versioned-app-patches.sh" apply
