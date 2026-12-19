-- insert modeでもcursorの見た目を変えない
vim.opt.guicursor = "n-v-c-i:block"

-- ターミナルモードでも <C-hjkl> でウィンドウ移動できるようにする（Claude Code 動作中でもペイン移動可能）
local function smart_move(dir)
  vim.cmd("wincmd " .. dir)
  if vim.bo.buftype == "terminal" then
    vim.cmd("startinsert")
  end
end

vim.keymap.set("n", "<C-h>", function() smart_move("h") end, { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", function() smart_move("j") end, { desc = "Move to lower window" })
vim.keymap.set("n", "<C-k>", function() smart_move("k") end, { desc = "Move to upper window" })
vim.keymap.set("n", "<C-l>", function() smart_move("l") end, { desc = "Move to right window" })

local esc_t = vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true)
local function term_smart_move(dir)
  vim.api.nvim_feedkeys(esc_t, "n", false)
  vim.schedule(function() smart_move(dir) end)
end

vim.keymap.set("t", "<C-h>", function() term_smart_move("h") end, { desc = "Move to left window" })
vim.keymap.set("t", "<C-j>", function() term_smart_move("j") end, { desc = "Move to lower window" })
vim.keymap.set("t", "<C-k>", function() term_smart_move("k") end, { desc = "Move to upper window" })
vim.keymap.set("t", "<C-l>", function() term_smart_move("l") end, { desc = "Move to right window" })
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
vim.keymap.set("t", "<C-[>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- タブラインのバッファ名を変更する（空文字で入力するとリセット）
vim.keymap.set("n", "<leader>br", function()
  local buf = vim.api.nvim_get_current_buf()
  local current = vim.b[buf].tabline_label or ""
  vim.ui.input({ prompt = "Buffer label: ", default = current }, function(input)
    if input == nil then return end
    vim.b[buf].tabline_label = input
    vim.cmd("redrawtabline")
  end)
end, { desc = "[Buffer-Rename]Rename buffer label" })

-- バッファ間の移動（[No Name] バッファはスキップする）
local function find_target_buffer(current_buf, direction)
  local bufs = {}
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[b].buflisted and vim.api.nvim_buf_get_name(b) ~= "" then
      table.insert(bufs, b)
    end
  end
  if #bufs == 0 then
    return nil
  end
  table.sort(bufs)

  if direction > 0 then
    for _, b in ipairs(bufs) do
      if b > current_buf then
        return b
      end
    end
    return bufs[1]
  end

  for i = #bufs, 1, -1 do
    if bufs[i] < current_buf then
      return bufs[i]
    end
  end
  return bufs[#bufs]
end

local function move_buffer(direction)
  local buf = vim.api.nvim_get_current_buf()
  local target = find_target_buffer(buf, direction)
  if not target or target == buf then
    return
  end
  vim.api.nvim_set_current_buf(target)
end

vim.keymap.set("n", "<S-Tab>", function() move_buffer(-1) end, { desc = "Prev buffer" })
vim.keymap.set("n", "<Tab>", function() move_buffer(1) end, { desc = "Next buffer" })

-- バッファのパスをクリップボードにコピー
vim.keymap.set("n", "<leader>yn", function() vim.fn.setreg("+", vim.fn.expand("%:t")) end, { desc = "[Yank-Name]Yank filename" })
vim.keymap.set("n", "<leader>yp", function() vim.fn.setreg("+", vim.fn.expand("%:.")) end, { desc = "[Yank-Path]Yank relative path" })
vim.keymap.set("n", "<leader>yP", function() vim.fn.setreg("+", vim.fn.expand("%:p")) end, { desc = "[Yank-Path]Yank absolute path" })

local statuscolumn_format = "%=%#LineNr#%{printf('%3d', v:lnum)} %#RelLineNr#%{printf('%2d', v:relnum)}%s"

-- 絶対行番号と相対行番号を両方表示する
vim.opt.number = true
vim.opt.relativenumber = true
vim.api.nvim_set_hl(0, "RelLineNr", { fg = "#7aa2f7" })
vim.opt.statuscolumn = statuscolumn_format

-- サインカラムを常に表示（gitsigns 等のサインが消えないようにする）
vim.opt.signcolumn = "yes:1"

-- フローティングウィンドウのデフォルトボーダー（診断・ホバー等）
vim.opt.winborder = "rounded"

-- Neovim 0.12+ 組み込み補完（o = LSP omnifunc, . = 現在バッファの単語）
vim.opt.autocomplete = true
vim.opt.complete = "o,."
vim.opt.completeopt = { "menu", "menuone", "noselect", "fuzzy", "popup" }
vim.keymap.set("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then
    return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
  end
  return "<Tab>"
end, { expr = true, desc = "Confirm completion or insert Tab" })

-- タブを半角スペース4つに
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

-- 長い行を折り返さない
vim.opt.wrap = false
vim.keymap.set("n", "<leader>uw", function()
  vim.opt.wrap = not vim.opt.wrap:get()
end, { desc = "[UI-Wrap]Toggle wrap" })

-- ヤンクをシステムクリップボードと共有する
-- これにより y でコピーしたものを Cmd+V で他のアプリに貼り付けられる
vim.opt.clipboard = "unnamedplus"

-- Ctrl+C / Ctrl+[ で Insert モードを抜けたとき InsertLeave が発火しないため明示的に Esc にマップする
vim.keymap.set("i", "<C-c>", "<Esc>", { desc = "Exit insert mode" })
vim.keymap.set("i", "<C-[>", "<Esc>", { desc = "Exit insert mode" })

-- ノーマルモードで Esc を押したら検索ハイライトを解除する（LazyVim 標準）
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

-- Normal モードに戻る・ウィンドウを移動したら常に ABC 入力に切り替える
-- JIS キーボードでかな入力のまま Normal モードに入るとキーが正しく解釈されないため
-- WinEnter を追加することで neo-tree 等から Ctrl+hjkl で移動した際もカバーする
vim.api.nvim_create_autocmd({ "InsertLeave", "TermLeave", "WinEnter", "FocusGained" }, {
  pattern = "*",
  callback = function()
    vim.fn.system("macism com.apple.keylayout.ABC")
  end,
})

vim.api.nvim_create_autocmd("TermOpen", {
  pattern = "*",
  callback = function()
    vim.opt_local.number = true
    vim.opt_local.relativenumber = true
    vim.opt_local.statuscolumn = statuscolumn_format
  end,
})

-- snacks.nvim が読み込まれている場合は terminal スタイルにも適用
local snacks_ok, Snacks = pcall(require, "snacks")
if snacks_ok then
  Snacks.config.style("terminal", {
    wo = {
      number = true,
      relativenumber = true,
      statuscolumn = statuscolumn_format,
    },
  })
end

-- 外部でファイルが変更されたとき自動的にリロードする
vim.opt.autoread = true

-- autoread はデフォルトではフォーカス取得時にしか発火しないため、
-- カーソルが止まったタイミングでも変更を検知するよう補完する
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  pattern = "*",
  callback = function()
    -- コマンドラインモード中は checktime を呼ばない（エラーになるため）
    if vim.fn.mode() ~= "c" then
      vim.cmd("checktime")
    end
  end,
})
