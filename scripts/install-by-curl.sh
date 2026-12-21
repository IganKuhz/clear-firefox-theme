#!/usr/bin/env bash
set -euo pipefail

# Usage: bash <(curl -fsSL https://raw.githubusercontent.com/IganKuhz/clear-firefox-theme/main/scripts/install-by-curl.sh)
repo=${THEME_REPO:-IganKuhz/clear-firefox-theme}
ref=${THEME_REF:-main}
if [[ ! "$repo" =~ ^[a-zA-Z0-9_.-]+/[a-zA-Z0-9_.-]+$ ]] ||
   [[ ! "$ref" =~ ^[a-zA-Z0-9_.-]+$ ]]; then
  echo "Set THEME_REPO=owner/repository (optionally THEME_REF=branch)." >&2
  exit 2
fi
command -v curl >/dev/null || { echo "curl is required." >&2; exit 1; }
command -v tar >/dev/null || { echo "tar is required." >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
curl -fsSL "https://github.com/$repo/archive/refs/heads/$ref.tar.gz" |
  tar -xz -C "$tmp" --strip-components=1
bash "$tmp/scripts/install.sh" "$@"
