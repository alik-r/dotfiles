# dotfiles

Neovim + tmux dev setup. Daily use and all keys: [QUICKSTART.md](QUICKSTART.md).

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/alik-r/dotfiles/main/install.sh | bash
```

This clones the repo to `~/dotfiles`. To pass an option, end the command with `| bash -s -- --all`,
or run `~/dotfiles/install.sh --all` once it is cloned.

| Option | Installs |
|---|---|
| (none) | full setup: tools, Neovim, tmux, shell, font |
| `--notes` | adds the `note` command, obsidian.nvim and chafa (images in the terminal) |
| `--agent` | adds the [Pi](https://pi.dev) coding agent |
| `--all` | full setup + both add-ons |
| `--minimal` | servers: CLI tools, tmux and shell only; never uses sudo |
| `--font-only` | only the font |

`--notes` and `--agent` can be combined, and run the full setup first if it is missing.
Re-running is safe: replaced files are backed up. Tools go into `~/.local`; only missing
`git curl tmux unzip make gcc` need sudo (apt).

**Font:** icons need a Nerd Font on the machine your *terminal* runs on. On WSL the installer adds it to
Windows and Windows Terminal; on a Linux desktop, select it in your terminal afterwards. When you
work over SSH, run `--font-only` on the machine you connect from.

## Upgrade

```bash
cd ~/dotfiles && git pull && ./install.sh --all   # or only the options this machine uses
```

- `git pull` alone updates everything that is linked (see Layout).
- `./install.sh` also updates tools, Neovim plugins and language servers, but not add-ons.
- New versions: change the numbers at the top of `install.sh`, `scripts/agent.sh` or `scripts/notes.sh`.
- Neovim plugins: `:lua vim.pack.update()`, `:w` to confirm, then commit `nvim/nvim-pack-lock.json`.

## Layout

| Path | Linked to | What |
|---|---|---|
| `nvim/` | `~/.config/nvim` | [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) (base commit `8e35dbe`); changes are marked `[dotfiles]`, additions are in `lua/custom/` |
| `tmux/tmux.conf` | `~/.config/tmux/tmux.conf` | tmux settings, weather location |
| `shell/bashrc` | sourced from `~/.bashrc` | PATH, editor, history, fzf keys, aliases, `NOTES_DIR` |
| `bin/` | `~/.local/bin/` | `tmux-sessionizer` (projects), `tmux-weather` (wttr.in, cached 30 min), `note` |
| `agent/` | `~/.pi/agent/` | Pi models, plugins, extensions and global rules. `settings.json` is merged, not linked: re-run `--agent` after editing it |
| `scripts/` | | installers for the add-ons and the font |
| `tests/note.sh`, `agent/permission-gate.test.ts` | | run after editing `bin/note` (`tests/note.sh`) or the Pi permission gate (`node agent/permission-gate.test.ts`) |

**Tools:** nvim, ripgrep, fd, fzf, bat, yq, tree-sitter CLI, Node.js (Mason needs npm).

**Language servers and formatters** (`:Mason`): gopls, goimports, terraformls, yamlls, ansiblels, ansible-lint,
bashls, shellcheck, shfmt, lua_ls, stylua.

## Good to know

- **Ansible:** YAML in `playbooks/`, `roles/`, `tasks/`, `handlers/` or next to an `ansible.cfg` uses
  ansiblels instead of yamlls. Ansible itself comes with Mason's ansible-lint.
- **YAML schemas:** automatic for well-known files (GitHub Actions, compose, Chart.yaml). For others, put
  `# yaml-language-server: $schema=<url>` on the first line.
- **Clipboard over SSH:** yanks reach your local clipboard (OSC 52). To paste from it, use your terminal's paste key.
