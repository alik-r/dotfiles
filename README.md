# dotfiles

Neovim + tmux dev setup.

```bash
curl -fsSL https://raw.githubusercontent.com/alik-r/dotfiles/main/install.sh | bash
# or
git clone https://github.com/alik-r/dotfiles ~/dotfiles && ~/dotfiles/install.sh
```

No root needed: tools go into `~/.local`. If `git curl tmux unzip make gcc` are missing it
installs them with `apt` (asks for sudo). Re-running is safe; bump versions at the top of
`install.sh` to upgrade. On servers use `install.sh --minimal`: no apt/sudo, Node, tree-sitter CLI,
Neovim config or Nerd Font. The [Pi](https://pi.dev) coding agent and the notes setup are opt-in: `install.sh --agent --notes`,
or `install.sh --all` for everything. Add-ons run the full install first if it is missing.

**Font (client side):** icons need a Nerd Font on the machine your *terminal* runs on.
`install.sh` handles it automatically (`scripts/nerd-font.sh`):

- **WSL**: installs JetBrainsMono Nerd Font Mono into Windows (per-user, no admin) and sets it
  as Windows Terminal's default font. Restart Windows Terminal afterwards.
- **Linux desktop**: installs into `~/.local/share/fonts`; select it in your terminal.
- **SSH server**: skipped. On the machine you SSH from, run `install.sh --font-only`
  (or `curl -fsSL .../install.sh | bash -s -- --font-only`).

## Layout

| Path | Linked to | What |
|---|---|---|
| `nvim/` | `~/.config/nvim` | [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) (base commit `8e35dbe`) + changes marked `[dotfiles]` |
| `nvim/lua/custom/` | | custom additions: tmux navigation, Neogit, Ansible filetypes, OSC 52 clipboard, installer bootstrap |
| `nvim/nvim-pack-lock.json` | | pinned plugin versions (commit it) |
| `tmux/tmux.conf` | `~/.config/tmux/tmux.conf` | prefix `Ctrl+a` |
| `bin/tmux-sessionizer` | `~/.local/bin/` | fuzzy project → tmux session |
| `bin/tmux-weather` | `~/.local/bin/` | weather in the tmux bar (wttr.in, cached 30 min; set `TMUX_WEATHER_LOCATION`) |
| `bin/note` | `~/.local/bin/` | notes vault: open, create, sync (`--notes`; clones the private repo on first use) |
| `agent/` | `~/.pi/agent/` | Pi settings, pinned plugins, OpenRouter routing (no data collection), global rules. `settings.json` is copied, not linked: re-run `--agent` after editing it |
| `shell/bashrc` | sourced from `~/.bashrc` | PATH, `EDITOR=nvim`, history size, bat theme, weather location, fzf keys, aliases |

Installed tools: nvim, ripgrep, fd, fzf, tree-sitter CLI, Node.js (npm, for Mason), bat, yq.
`yq` reads YAML and JSON; `jyq` is `yq` for piped JSON (`kubectl ... -o json | jyq '.items[].metadata.name'`).
LSPs/formatters via Mason (`:Mason`): gopls, terraformls, yamlls (+SchemaStore), ansiblels
(+ansible-lint, ansible-core), bashls (+shellcheck), lua_ls, goimports, shfmt, stylua.

## Workflow

One tmux session per project: `t` (or `prefix f` inside tmux) → pick a dir under `~` →
session with window 1 `nvim .` and window 2 a shell. Sessions survive SSH disconnects and
closing the terminal: `tmux attach`.

Daily usage and all key tables (tmux, Neovim, VS Code → Neovim): [QUICKSTART.md](QUICKSTART.md).

## Notes

- **Ansible**: YAML under `playbooks/`, `roles/`, `tasks/`, `handlers/` or next to an
  `ansible.cfg` gets filetype `yaml.ansible` → ansiblels instead of yamlls
  (`nvim/lua/custom/plugins/filetypes.lua`). Ansible itself comes from Mason's ansible-lint venv.
- **YAML schemas**: automatic for well-known files (GitHub Actions, compose, Chart.yaml, ...).
  Others: `# yaml-language-server: $schema=<url>` at the top.
- **Clipboard over SSH**: yanks are sent to your local clipboard via OSC 52; paste from local
  with your terminal's paste key.
