-- Neovim 組み込みの Tree-sitter ハイライトを各ファイルタイプで自動有効化する
-- nvim-treesitter (0.10+) はクエリとパーサーのみ提供し、ハイライトの有効化はユーザー側で行う仕様
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter-highlight", { clear = true }),
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
