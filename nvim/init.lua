-- Space をリーダーキーに設定
-- キーマップより前に宣言する必要がある
vim.g.mapleader = " "

require("config.editor")
require("config.close-buffers")
require("config.colorscheme")
require("config.neo-tree")
require("config.telescope")
require("config.claudecode")
require("config.lualine")
require("config.winresizer")
require("config.toggleterm")
require("config.gitsigns")
require("config.accelerated-jk")
require("config.scrollbar")
require("config.auto-save")
require("config.cmp")
require("config.lsp")
require("config.venv-selector")
require("config.render-markdown")
require("config.markdown-table-wrap")
require("config.emacs-insert")
require("config.clever-f")
