#!/usr/bin/env bash
# Install the notes setup: `note` command, obsidian.nvim and chafa (images in the terminal).
# Run via: install.sh --notes   (needs nvim, fzf and bat, which a full install.sh provides)
set -euo pipefail

OBSIDIAN_NVIM_VERSION=3.16.10
CHAFA_VERSION=1.18.3

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
BIN="$HOME/.local/bin"
PLUGIN="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/pack/notes/opt/obsidian.nvim"
export PATH="$BIN:$PATH"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*" >&2; }

command -v nvim >/dev/null || { warn "nvim not found: run install.sh without options first"; exit 1; }
mkdir -p "$BIN"

# nvim/lua/custom/plugins/notes.lua does nothing until this plugin exists
if [[ "$(git -C "$PLUGIN" describe --tags 2>/dev/null)" != "v$OBSIDIAN_NVIM_VERSION" ]]; then
  info "Installing obsidian.nvim $OBSIDIAN_NVIM_VERSION"
  rm -rf "$PLUGIN"
  git -c advice.detachedHead=false clone -q --depth 1 --branch "v$OBSIDIAN_NVIM_VERSION" https://github.com/obsidian-nvim/obsidian.nvim "$PLUGIN"
fi

if [[ "$(chafa --version 2>/dev/null | head -1)" != *"$CHAFA_VERSION" ]]; then
  if [[ "$(uname -m)" == x86_64 ]]; then
    info "Installing chafa $CHAFA_VERSION"
    name="chafa-$CHAFA_VERSION-1-x86_64-linux-gnu"
    curl -fsSL --retry 3 "https://hpjansson.org/chafa/releases/static/$name.tar.gz" | tar -xzO "$name/chafa" >"$BIN/chafa.tmp"
    chmod 755 "$BIN/chafa.tmp"
    mv "$BIN/chafa.tmp" "$BIN/chafa"
  else
    warn "No ready-made chafa for $(uname -m): notes work, images don't"
  fi
fi

ln -sfn "$DOTFILES/bin/note" "$BIN/note"
info "Done. Open a new shell, then run: note   (downloads the vault; needs your GitHub SSH key)"
