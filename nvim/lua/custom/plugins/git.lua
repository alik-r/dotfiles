-- Neogit: git status panel like VS Code's Source Control (Tab = diff, s/u = stage/unstage, x = discard).
--  Press ? in it for all keys. Side-by-side diff of the current file: <leader>gd (gitsigns).
vim.pack.add { 'https://github.com/NeogitOrg/neogit' }
require('neogit').setup { kind = 'split' } -- 'split' = panel at the bottom; 'tab' = full tab, 'vsplit' = side

-- Line-level git (hunks, blame) is gitsigns: see the <leader>h keymaps in init.lua.

vim.keymap.set('n', '<leader>gg', '<Cmd>Neogit<CR>', { desc = '[G]it: Neo[g]it status' })
vim.keymap.set('n', '<leader>gd', '<Cmd>Gitsigns diffthis<CR>', { desc = '[G]it [d]iff file (side-by-side)' })
vim.keymap.set('n', '<leader>gb', '<Cmd>Gitsigns blame<CR>', { desc = '[G]it [b]lame (file)' })
vim.keymap.set('n', '<leader>gs', function() require('telescope.builtin').git_status() end, { desc = '[G]it [s]tatus (changed files)' })
vim.keymap.set('n', '<leader>gc', function() require('telescope.builtin').git_bcommits() end, { desc = '[G]it [c]ommits for this file' })
