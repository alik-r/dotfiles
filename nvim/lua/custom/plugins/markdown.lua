-- Render markdown in the buffer (headings, tables, code blocks, checkboxes).
-- The cursor line shows raw text, so editing still works. Toggle with <leader>tm.
vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }
require('render-markdown').setup {
  heading = { backgrounds = {} }, -- no coloured line behind headings
  bullet = { icons = { '•', '◦', '▪', '▫' } }, -- smaller than the default ●○◆◇
}
vim.keymap.set('n', '<leader>tm', '<cmd>RenderMarkdown toggle<cr>', { desc = '[T]oggle [M]arkdown render' })
