# Quick start

Install and upgrade: [README.md](README.md). Open a new shell after installing.

## Projects

```bash
t                     # pick a folder under ~: opens a tmux session with nvim and a shell window
t ~/path/to/project   # open any other folder
tmux attach           # come back after a disconnect or closing the terminal
```

## Shell

- `Ctrl+r` search history, `Ctrl+t` pick a file, `Alt+c` jump to a folder
- `v` is nvim, `cat` is bat (plain cat: `\cat`)
- `yq` reads YAML and JSON; `jyq` is for piped JSON: `kubectl get pods -o json | jyq '.items[].metadata.name'`

## Notes (`install.sh --notes`)

```bash
note                  # pick a note
note lsm tree         # open it, or create it
note -a some idea     # add a line to inbox.md
note sync             # commit, pull, push (also runs when you open and close a note)
```

| In a note | Action |
|---|---|
| `[[` | link to a note (completes names) |
| `Enter` / `Ctrl+o` | follow the link / go back |
| `Space n b` | backlinks: notes that link here |
| `Space n i` | show the image on this line (any key closes it) |
| `Space n p` | paste an image from the clipboard |

- The vault is `$NOTES_DIR` (default `~/obsidian`), downloaded on first use with your GitHub SSH key.
  Everything in it is pushed, so keep secrets out.
- Same lines changed on two PCs: `cd $NOTES_DIR && git pull --rebase`, fix the marked lines, `git add -A`,
  `git rebase --continue` (close the message with `:wq`), `note sync`.

## Pi (`install.sh --agent`)

- First time: run `pi`, then `/login`.
- `ask "how to create a user in ubuntu?"` or `df -h | ask "is this ok?"`: one-off question, can't run commands.
- `/subagents-toggle`: turns subagents on or off in this session (off by default, they cost tokens).

## tmux (prefix = `Ctrl+a`)

| Keys | Action |
|---|---|
| `prefix f` | switch or create a project session |
| `prefix S` | new plain shell session (asks for a name) |
| `prefix s` | list sessions |
| `prefix c` / `prefix 1-9` | new window / go to window |
| `prefix \|` / `prefix -` | split side by side / top and bottom |
| `Ctrl+h/j/k/l` | move between panes and Neovim splits |
| `prefix H/J/K/L` | resize the current pane |
| `prefix z` | zoom the current pane |
| `prefix x` | close the current pane |
| `prefix [` | scroll and copy mode (`v` select, `y` copy) |
| `prefix d` | detach |
| `prefix Ctrl+l` | clear the shell (plain `Ctrl+l` moves between panes) |
| `prefix r` | reload `tmux.conf` |

## Neovim (leader = `Space`; press it and wait to see every key)

| VS Code | Neovim |
|---|---|
| Ctrl+P (files) | `Space s f` |
| Ctrl+Shift+F (grep) | `Space s g` (word under cursor: `Space s w`) |
| Open tabs | `Space Space` (buffers) |
| Recent files | `Space s .` |
| Explorer | `\` (toggle neo-tree; `a` new file, `?` help) |
| F12 go to definition | `grd` (back: `Ctrl+o`) |
| Shift+F12 references | `grr` |
| Go to implementation | `gri` |
| Hover docs | `K` |
| F2 rename | `grn` |
| Ctrl+. quick fix | `gra` |
| Ctrl+Shift+O symbols | `gO` (workspace: `gW`) |
| Problems panel | `Space s d`, next/prev `]d` / `[d` |
| Format | `Space f` (auto on save: Go, Terraform, Lua) |
| Completion | `Ctrl+n/p` select, `Ctrl+y` accept, `Ctrl+Space` open |
| Source control | `Space g g` (Neogit, `?` for keys), `Space g d` side-by-side diff, `Space g s` changed files |
| GitLens blame | `Space h b` line, `Space g b` file, `Space t b` inline toggle |
| Next/prev change | `]c` / `[c`; stage/reset hunk `Space h s` / `Space h r`; preview `Space h p` |
| Markdown preview | `Space t m` (toggle rendering in the buffer) |
| Command palette | `Space s c`; all keymaps `Space s k` |
| Save / close | `:w` / `:q` |

## Something broken

`:checkhealth` in Neovim, `:Mason` for language servers and tools.
