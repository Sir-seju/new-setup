#!/usr/bin/env bash

set -Eeuo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP_ROOT="$HOME/.new-setup-backups/$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
SKIP_GRAYMATTER=0
SKIP_VSCODE=0

usage() {
  cat <<'EOF'
Usage: ./setup.sh [options]

Options:
  --dry-run          Print planned actions without changing the Mac
  --skip-graymatter  Do not install the GrayMatter desktop app
  --skip-vscode      Do not install VS Code extensions or link its settings
  -h, --help         Show this help
EOF
}

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-graymatter) SKIP_GRAYMATTER=1 ;;
    --skip-vscode) SKIP_VSCODE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

log() {
  printf '\n\033[1;34m==> %s\033[0m\n' "$*"
}

run() {
  printf '  +'
  printf ' %q' "$@"
  printf '\n'
  if ((DRY_RUN == 0)); then
    "$@"
  fi
}

backup_path() {
  local target="$1"
  [[ -e "$target" || -L "$target" ]] || return 0

  run mkdir -p "$BACKUP_ROOT"
  run mv "$target" "$BACKUP_ROOT/$(basename "$target")"
}

link_config() {
  local source="$1"
  local target="$2"

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    printf '  = %s already linked\n' "$target"
    return 0
  fi

  backup_path "$target"
  run mkdir -p "$(dirname "$target")"
  run ln -s "$source" "$target"
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  printf 'This bootstrap supports macOS only.\n' >&2
  exit 1
fi

log "Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  if ((DRY_RUN)); then
    printf '  + xcode-select --install\n'
  else
    xcode-select --install
    printf '\nFinish the Apple Command Line Tools installer, then rerun ./setup.sh.\n'
    exit 0
  fi
else
  printf '  = already installed\n'
fi

log "Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  if ((DRY_RUN)); then
    printf '  + install Homebrew from brew.sh\n'
  else
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
else
  printf '  = already installed\n'
fi

if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
elif ((DRY_RUN == 0)); then
  printf 'Homebrew is not available after installation.\n' >&2
  exit 1
fi

if command -v brew >/dev/null 2>&1; then
  run brew bundle --file "$REPO_ROOT/Brewfile"
fi

log "Oh My Zsh"
if [[ ! -d "$HOME/.oh-my-zsh/.git" ]]; then
  run git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
else
  printf '  = already installed\n'
fi

log "Shell configuration"
link_config "$REPO_ROOT/configs/shell/zshrc" "$HOME/.zshrc"
link_config "$REPO_ROOT/configs/shell/zshrc_aliases" "$HOME/.zshrc_aliases"
link_config "$REPO_ROOT/configs/shell/p10k.zsh" "$HOME/.p10k.zsh"

log "Python via uv"
if command -v uv >/dev/null 2>&1; then
  run uv python install --default
else
  printf '  ! uv is unavailable; rerun after Homebrew finishes.\n' >&2
fi

log "Vim and Neovim"
link_config "$REPO_ROOT/configs/vim/vimrc" "$HOME/.vimrc"
link_config "$REPO_ROOT/configs/nvim" "$HOME/.config/nvim"

DRACULA_VIM="$HOME/.vim/pack/themes/start/dracula"
if [[ ! -d "$DRACULA_VIM/.git" ]]; then
  run mkdir -p "$(dirname "$DRACULA_VIM")"
  run git clone --depth 1 https://github.com/dracula/vim.git "$DRACULA_VIM"
else
  printf '  = Vim Dracula theme already installed\n'
fi

if command -v nvim >/dev/null 2>&1; then
  run nvim --headless "+Lazy! sync" +qa
fi

log "iTerm2 Dracula profile"
ITERM_DYNAMIC_DIR="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
run mkdir -p "$ITERM_DYNAMIC_DIR"
if ((DRY_RUN)); then
  printf '  + install %s\n' "$ITERM_DYNAMIC_DIR/sirseju-dracula.json"
else
  cp "$REPO_ROOT/configs/iterm2/sirseju-dracula.json" "$ITERM_DYNAMIC_DIR/sirseju-dracula.json"
  defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "B725FA48-3B9D-4B1E-86E6-54CF459A7D49"
fi

if ((SKIP_VSCODE == 0)); then
  log "VS Code"
  VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
  link_config "$REPO_ROOT/configs/vscode/settings.json" "$VSCODE_USER_DIR/settings.json"
  link_config "$REPO_ROOT/configs/vscode/keybindings.json" "$VSCODE_USER_DIR/keybindings.json"

  CODE_BIN="$(command -v code || true)"
  if [[ -z "$CODE_BIN" && -x "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]]; then
    CODE_BIN="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
  fi

  if [[ -n "$CODE_BIN" ]]; then
    while IFS= read -r extension; do
      [[ -n "$extension" && "$extension" != \#* ]] || continue
      run "$CODE_BIN" --install-extension "$extension" --force
    done < "$REPO_ROOT/configs/vscode/extensions.txt"
  else
    printf '  ! VS Code CLI not found; rerun after opening VS Code once.\n' >&2
  fi
fi

if ((SKIP_GRAYMATTER == 0)); then
  log "GrayMatter"
  if ((DRY_RUN)); then
    run "$REPO_ROOT/scripts/install-graymatter.sh" --dry-run
  else
    "$REPO_ROOT/scripts/install-graymatter.sh"
  fi
fi

log "Verification"
if ((DRY_RUN)); then
  printf '  + %s\n' "$REPO_ROOT/scripts/check.sh"
else
  "$REPO_ROOT/scripts/check.sh"
fi

printf '\n\033[1;32mSetup complete. Open a new iTerm2 window to use the new shell.\033[0m\n'
if [[ -d "$BACKUP_ROOT" ]]; then
  printf 'Previous config was backed up to %s\n' "$BACKUP_ROOT"
fi
