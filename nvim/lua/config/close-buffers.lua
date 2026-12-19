require('close_buffers').setup({
  preserve_window_layout = { 'this' },
})

local cb = require('close_buffers')

vim.keymap.set('n', '<leader>bd', function() cb.delete({ type = 'this' }) end, { desc = '[Buffer-Delete]Delete buffer' })
vim.keymap.set('n', '<leader>bo', function() cb.delete({ type = 'other' }) end, { desc = '[Buffer-Other]Delete other buffers' })
vim.keymap.set('n', '<leader>ba', function() cb.delete({ type = 'all' }) end, { desc = '[Buffer-All]Delete all buffers' })
