-- nvim-cmp が対応している補完機能を pyright に伝える
-- これにより LSP がより詳細な補完候補を返すようになる
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- Neovim 0.11+ 組み込みの LSP 設定 API を使う
vim.lsp.config("pyright", {
  capabilities = capabilities,
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  -- pyproject.toml / setup.py / .git があるディレクトリをプロジェクトルートとみなす
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg", ".git" },
  settings = {
    python = {
      analysis = {
        -- スタブがない場合もライブラリのソースコードから型を推論する
        useLibraryCodeForTypes = true,
      },
    },
  },
})
vim.lsp.enable("pyright")

vim.lsp.config("typescript-language-server", {
  capabilities = capabilities,
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
  },

  root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
})
vim.lsp.enable("typescript-language-server")

-- 診断フロートにボーダーを付けてエディタ本文と区別しやすくする
vim.diagnostic.config({
  float = { border = "rounded" },
})

-- 現在のバッファの LSP を停止して再起動するコマンド（nvim-lspconfig の LspRestart 相当）
vim.api.nvim_create_user_command("LspRestart", function()
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    client:stop()
  end
  vim.defer_fn(function() vim.cmd("edit") end, 200)
end, {})

-- 診断メッセージのキーマップ（LSP 接続前から有効なためグローバルに設定）
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "[Code-Diagnostics]Open line diagnostics" })  -- カーソル行のエラー詳細（LazyVim 標準）
vim.keymap.set("n", "]d",        vim.diagnostic.goto_next,  { desc = "Next diagnostic" })   -- 次のエラーへ
vim.keymap.set("n", "[d",        vim.diagnostic.goto_prev,  { desc = "Previous diagnostic" })   -- 前のエラーへ

-- LSP が接続したバッファにだけキーマップを設定する
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local bufnr = args.buf
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "[Go-Definition]Go to definition" })  -- 定義ジャンプ
    vim.keymap.set("n", "K",  vim.lsp.buf.hover,      { buffer = bufnr, desc = "Hover documentation" })             -- ホバードキュメント
    vim.keymap.set("n", "gr", vim.lsp.buf.references, { buffer = bufnr, desc = "[Go-References]Go to references" }) -- 参照一覧

  end,
})
