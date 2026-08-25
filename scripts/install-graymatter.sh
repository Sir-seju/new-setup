#!/usr/bin/env bash

set -Eeuo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

REPOSITORY="Sir-seju/graymatter"
APPLICATION="/Applications/GrayMatter.app"

if [[ "$(uname -m)" != "arm64" ]]; then
  printf 'GrayMatter currently publishes an Apple Silicon DMG only; skipping on %s.\n' "$(uname -m)" >&2
  exit 0
fi

if ((DRY_RUN)); then
  printf '  + download the latest %s Apple Silicon DMG\n' "$REPOSITORY"
  printf '  + install GrayMatter.app in /Applications\n'
  exit 0
fi

release_json="$(curl -fsSL "https://api.github.com/repos/$REPOSITORY/releases/latest")"
version="$(jq -r '.tag_name' <<<"$release_json")"
download_url="$(jq -r '.assets[] | select(.name | endswith("-arm64.dmg")) | .browser_download_url' <<<"$release_json" | head -n 1)"

if [[ -z "$download_url" || "$download_url" == "null" ]]; then
  printf 'No Apple Silicon DMG found in the latest GrayMatter release.\n' >&2
  exit 1
fi

temp_dir="$(mktemp -d)"
mount_dir="$temp_dir/mount"
dmg="$temp_dir/graymatter.dmg"
mounted=0

cleanup() {
  if ((mounted)); then
    hdiutil detach "$mount_dir" -quiet || true
  fi
  find "$temp_dir" -depth -delete 2>/dev/null || true
}
trap cleanup EXIT

printf '  + downloading GrayMatter %s\n' "$version"
curl -fL --progress-bar "$download_url" -o "$dmg"
mkdir -p "$mount_dir"
hdiutil attach "$dmg" -nobrowse -readonly -mountpoint "$mount_dir" -quiet
mounted=1

source_app="$(find "$mount_dir" -maxdepth 1 -type d -name 'GrayMatter.app' -print -quit)"
if [[ -z "$source_app" ]]; then
  printf 'The GrayMatter DMG did not contain GrayMatter.app.\n' >&2
  exit 1
fi

if [[ -w /Applications ]]; then
  ditto "$source_app" "$APPLICATION"
else
  sudo ditto "$source_app" "$APPLICATION"
fi

printf '  = installed GrayMatter %s\n' "$version"
