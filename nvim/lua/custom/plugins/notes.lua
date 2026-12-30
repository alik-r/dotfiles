-- Notes vault (see bin/note): [[link]] completion, Enter follows a link, backlinks, image paste.
-- Opt-in: install.sh --notes installs the plugin; without it this file does nothing.
if not pcall(vim.cmd.packadd, 'obsidian.nvim') then return end

local vault = vim.env.NOTES_DIR -- set in shell/bashrc
if not vault or not vim.uv.fs_stat(vault) then return end -- not cloned on this machine

require('obsidian').setup {
  legacy_commands = false,
  workspaces = { { name = 'notes', path = vault } },
  notes_subdir = 'notes',
  new_notes_location = 'notes_subdir',
  note_id_func = function(title) return title or os.date '%Y-%m-%d %H%M' end, -- file name = title
  note = { template = 'note.md' },
  templates = { folder = 'templates' },
  attachments = { folder = 'assets' },
  frontmatter = { enabled = false }, -- never rewrite the top of a note
  ui = { enabled = false }, -- render-markdown does this
}

-- Show the image on the cursor line, full screen, until a key is pressed (needs a Sixel terminal).
local function show_image()
  if vim.fn.executable 'chafa' == 0 then return vim.notify('chafa is not installed', vim.log.levels.WARN) end
  local line = vim.api.nvim_get_current_line()
  local name = line:match '!%[%[([^%]|]+)' or line:match '!%[.-%]%(([^)]+)%)'
  local path = name and vim.fs.find(vim.fs.basename(name), { path = vault, type = 'file' })[1]
  if not path then return vim.notify('No local image on this line', vim.log.levels.WARN) end
  local size = ('%dx%d'):format(vim.o.columns, vim.o.lines - 1)
  local out = vim.system({ 'chafa', '-f', 'sixel', '--polite', 'on', '--dither', 'none', '-s', size, path }):wait()
  if out.code ~= 0 then return vim.notify(out.stderr, vim.log.levels.ERROR) end
  vim.api.nvim_ui_send('\27[2J\27[H' .. out.stdout)
  vim.fn.getcharstr()
  vim.cmd.mode() -- redraw
end

vim.keymap.set('n', '<leader>nb', '<Cmd>Obsidian backlinks<CR>', { desc = '[N]otes: [b]acklinks' })
vim.keymap.set('n', '<leader>np', '<Cmd>Obsidian paste_img<CR>', { desc = '[N]otes: [p]aste image' })
vim.keymap.set('n', '<leader>ni', show_image, { desc = '[N]otes: show [i]mage' })
