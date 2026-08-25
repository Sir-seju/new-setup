#!/usr/bin/env bash

set -Eeuo pipefail

failed=0

check_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    printf '  ✓ %-10s %s\n' "$command_name" "$(command -v "$command_name")"
  else
    printf '  ✗ %-10s missing\n' "$command_name" >&2
    failed=1
  fi
}

for command_name in brew git nvim uv python3 fzf rg fd jq eza; do
  check_command "$command_name"
done

if command -v nvim >/dev/null 2>&1; then
  if output="$(nvim --headless '+qa' 2>&1)" && ! grep -Eq 'Error detected|E[0-9]{3,4}:' <<<"$output"; then
    printf '  ✓ Neovim starts cleanly\n'
  else
    printf '  ✗ Neovim startup failed:\n%s\n' "$output" >&2
    failed=1
  fi
fi

if [[ -d /Applications/iTerm.app ]]; then
  printf '  ✓ iTerm2 installed\n'
else
  printf '  ✗ iTerm2 missing\n' >&2
  failed=1
fi

if [[ -d "/Applications/Visual Studio Code.app" ]]; then
  printf '  ✓ VS Code installed\n'
else
  printf '  ✗ VS Code missing\n' >&2
  failed=1
fi

exit "$failed"
