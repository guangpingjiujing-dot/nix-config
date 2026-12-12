require("venv-selector").setup({
  settings = {
    options = {
      on_venv_activate_callback = function()
        vim.cmd("lsp restart")
      end,
    },
  },
})

-- Code-Venv LazyVim 準拠
vim.keymap.set("n", "<leader>cv", "<cmd>VenvSelect<cr>", { desc = "[Code-Venv]Select Python venv" })
