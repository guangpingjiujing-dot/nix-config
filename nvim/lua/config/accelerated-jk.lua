require("accelerated-jk").setup()

vim.keymap.set("n", "j", "<Plug>(accelerated_jk_gj)", { desc = "Accelerated move down" })
vim.keymap.set("n", "k", "<Plug>(accelerated_jk_gk)", { desc = "Accelerated move up" })