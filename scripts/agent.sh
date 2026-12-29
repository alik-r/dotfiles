#!/usr/bin/env bash
# Install the Pi coding agent (https://pi.dev) and set up its config from agent/.
# Run via: install.sh --agent   (needs Node.js, which a full install.sh provides)
# Pi and its plugins run with your full user rights: bump versions here and in
# agent/settings.json only after a look at what changed.
set -euo pipefail

PI_VERSION=1.12.0

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
BIN="$HOME/.local/bin"
PREFIX="$HOME/.local/opt/pi"
CONF="$HOME/.pi/agent"
export PATH="$BIN:$PATH"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*" >&2; }

command -v npm >/dev/null || { warn "npm not found: run install.sh without options first"; exit 1; }

mkdir -p "$BIN"
if [[ "$("$BIN/pi" --version 2>/dev/null)" != "$PI_VERSION" ]]; then
  info "Installing Pi $PI_VERSION"
  npm install -g --prefix "$PREFIX" --ignore-scripts --no-audit --no-fund --loglevel=error "@earendil-works/pi-coding-agent@$PI_VERSION"
  ln -sfn "$PREFIX/bin/pi" "$BIN/pi"
fi

mkdir -p "$CONF/extensions" "$CONF/themes"
chmod 700 "$CONF" # holds auth.json
for f in models.json AGENTS.md i-have-adhd.json extensions/permission-gate.ts extensions/subagents-toggle.ts themes/gruvbox-material.json; do
  src="$DOTFILES/agent/$f" dst="$CONF/$f"
  [[ "$(readlink "$dst" || true)" == "$src" ]] && continue
  if [[ -e "$dst" || -L "$dst" ]]; then
    warn "Backing up $dst"
    mv "$dst" "$dst.bak.$(date +%Y%m%d%H%M%S)"
  fi
  ln -s "$src" "$dst"
  info "Linked $dst"
done

# settings.json is merged, not linked: Pi writes its own state there (chosen model, seen changelogs).
# Values from the repo win, so a re-run resets the default model and plugin list.
node - "$DOTFILES/agent/settings.json" "$CONF/settings.json" <<'JS'
const fs = require("fs");
const [src, dst] = process.argv.slice(2);
const local = fs.existsSync(dst) ? JSON.parse(fs.readFileSync(dst, "utf8")) : {};
const merged = { ...local, ...JSON.parse(fs.readFileSync(src, "utf8")) };
fs.rmSync(dst, { force: true }); // may be a symlink from an older install
fs.writeFileSync(dst, JSON.stringify(merged, null, 2) + "\n");
JS

info "Installing Pi plugins"
# Any start installs what settings.json lists, but Pi exits 0 when a plugin fails to install or load.
out=$(cd "$HOME" && pi --list-models </dev/null 2>&1) || { printf '%s\n' "$out" >&2; exit 1; }
if grep -Ei "npm error|failed to (install|load extension)" <<<"$out" >&2; then
  warn "A plugin is not working (maybe the safety net). Fix this before using Pi."
  exit 1
fi

info "Done. Run pi, then /login openrouter (the key stays in $CONF/auth.json)"
