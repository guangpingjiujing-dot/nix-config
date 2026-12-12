-- nvim-cmp が対応している補完機能を全 LSP サーバーに共通で伝える
-- これにより LSP がより詳細な補完候補を返すようになる
local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("*", {
  capabilities = capabilities,
})

-- jdtls: ビルド設定ファイルがなければ .git まで遡らず、ファイル直下のディレクトリをルートにする
vim.lsp.config("jdtls", {
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    if fname == "" then
      return
    end

    local root = vim.fs.root(fname, {
      "pom.xml",
      "build.gradle",
      "build.gradle.kts",
      "settings.gradle",
      "settings.gradle.kts",
      "mvnw",
      "gradlew",
      ".project",
    })

    on_dir(root or vim.fs.dirname(fname))
  end,
})

-- jsonls: SchemaStore.nvim のスキーマを使って tsconfig.json / package.json 等の typo や型を検証する
vim.lsp.config("jsonls", {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})

-- Neovim 0.11+ 組み込みの LSP 設定 API + nvim-lspconfig のデフォルト設定を使う
vim.lsp.enable("pyright")
vim.lsp.enable("ts_ls")
vim.lsp.enable("jdtls")
vim.lsp.enable("jsonls")

-- 診断フロートにボーダーを付けてエディタ本文と区別しやすくする
vim.diagnostic.config({
  float = { border = "rounded" },
})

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
