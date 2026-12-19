local telescope = require("telescope")
local builtin = require("telescope.builtin")

local telescope_ignore = vim.fn.stdpath("config") .. "/telescope.ignore"

telescope.setup({
  defaults = {
    mappings = {
      i = { ["<C-c>"] = function() vim.cmd("stopinsert") end },
    },
    layout_config = {
      width = 0.95,
      height = 0.95,
      horizontal = {
        preview_width = 0.5,
      },
    },
    path_display = function(_, path)
      local tail = require("telescope.utils").path_tail(path)
      if #path == #tail then
        return tail
      end
      local dir = path:sub(1, #path - #tail - 1)
      local display = tail .. "  " .. dir
      -- dim the directory part (0-indexed, exclusive end)
      return display, { { { #tail + 2, #display }, "TelescopeResultsComment" } }
    end,
  },
  pickers = {
    find_files = {
      find_command = {
        "fd", "--type", "f", "--hidden", "--strip-cwd-prefix",
        "--ignore-file", telescope_ignore,
      },
    },
    live_grep = {
      additional_args = {
        "--hidden",
        "--ignore-file", telescope_ignore,
      },
    },
  },
  extensions = {
    fzf = {},
  },
})

telescope.load_extension("fzf")

vim.api.nvim_create_autocmd("User", {
  pattern = "TelescopePreviewerLoaded",
  callback = function()
    vim.wo.number = true
  end,
})

vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "[Find-Files]Find files" })
vim.keymap.set("n", "<leader>fs", builtin.live_grep, { desc = "[Find-Search]Live grep" })
-- キーマップ一覧を検索
vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "[Find-Keymaps]Find keymaps" })
