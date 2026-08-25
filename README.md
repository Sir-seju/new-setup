# macOS setup

One command turns a fresh Apple Silicon Mac into my working environment: Homebrew, iTerm2, Git, modern Python via `uv`, Neovim/Vim, Oh My Zsh, Powerlevel10k, fuzzy finding, shell history search, VS Code, my editor extensions, and GrayMatter.

## Quick start

```bash
git clone https://github.com/Sir-seju/new-setup.git ~/new-setup
cd ~/new-setup
./setup.sh
```

If macOS needs the Command Line Tools, the script opens Apple's installer and stops. Finish that installation, then run `./setup.sh` again.

The script is safe to rerun. Existing dotfiles are moved to a timestamped directory under `~/.new-setup-backups/` before the repo-managed files are linked.

## What it installs

- Homebrew packages declared in `Brewfile`
- iTerm2 with a repo-managed Dracula dynamic profile
- Oh My Zsh, Powerlevel10k, autosuggestions, syntax highlighting, fuzzy search, and substring history on the up/down arrows
- `uv` plus the latest stable managed Python, exposed as `python` and `python3`
- Neovim with Dracula, lualine, Telescope, Git helpers, completion, and native Neovim 0.11 LSP configuration
- Vim with the same Dracula theme
- VS Code settings, keybindings, extensions, and themes
- The latest Apple Silicon DMG release of [GrayMatter](https://github.com/Sir-seju/graymatter)

Machine-specific secrets and work paths do not belong here. Put them in `~/.zshrc_local`; the main shell config loads it when present.

## Options

```bash
./setup.sh --dry-run
./setup.sh --skip-graymatter
./setup.sh --skip-vscode
```

`--dry-run` prints the planned actions without installing or changing anything.

## Updating

Pull the repo and rerun the bootstrap:

```bash
git pull --ff-only
./setup.sh
```

Then open a new iTerm2 window. Run `p10k configure` at any time if you want to redesign the prompt.

## Layout

```text
.
├── Brewfile
├── setup.sh
├── configs
│   ├── iterm2
│   ├── nvim
│   ├── shell
│   ├── vim
│   └── vscode
└── scripts
    ├── check.sh
    └── install-graymatter.sh
```
