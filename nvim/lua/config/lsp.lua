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

vim.lsp.config("jdtls", {
  capabilities = capabilities,
  -- プロジェクトごとに独立した Eclipse ワークスペース（-data）を割り当てる
  -- jdtls ラッパーのデフォルトは cwd 名のハッシュを使うため、別パスの同名ディレクトリで衝突しうる
  cmd = function(dispatchers, config)
    local root_dir = config.root_dir or vim.fn.getcwd()
    local project_name = vim.fn.fnamemodify(root_dir, ":t")
    local workspace_dir = vim.fs.joinpath(
      vim.fn.stdpath("cache"),
      "jdtls",
      project_name .. "-" .. vim.fn.sha256(root_dir):sub(1, 8)
    )
    vim.fn.mkdir(workspace_dir, "p")
    return vim.lsp.rpc.start({ "jdtls", "-data", workspace_dir }, dispatchers, {
      cwd = config.cmd_cwd,
      env = config.cmd_env,
      detached = config.detached,
    })
  end,
  filetypes = { "java" },
  root_markers = {
    { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" },
    { "pom.xml", "build.gradle", "build.gradle.kts", "build.xml" },
    ".git",
  },
  init_options = {
    extendedClientCapabilities = {
      classFileContentsSupport = true,
    },
  },
  settings = {
    java = {
      signatureHelp = { enabled = true },
    },
  },
})
vim.lsp.enable("jdtls")

-- jdtls が返す jdt:// URI（JDK や依存ライブラリのクラスファイル）を開けるようにする
vim.api.nvim_create_autocmd("BufReadCmd", {
  pattern = "jdt://*",
  callback = function(args)
    local uri = vim.api.nvim_buf_get_name(args.buf)
    local clients = vim.lsp.get_clients({ name = "jdtls" })
    if #clients == 0 then
      return
    end
    local res = clients[1]:request_sync("java/classFileContents", { uri = uri }, 5000, args.buf)
    if not res or res.err or not res.result then
      return
    end
    local lines = vim.split(res.result:gsub("\r\n", "\n"), "\n", { plain = true })
    vim.bo[args.buf].modifiable = true
    vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, lines)
    vim.bo[args.buf].modifiable = false
    vim.bo[args.buf].modified = false
    vim.bo[args.buf].readonly = true
    vim.bo[args.buf].buftype = "nofile"
    vim.bo[args.buf].filetype = "java"
  end,
})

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
