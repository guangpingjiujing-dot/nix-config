local cmp = require("cmp")
local luasnip = require("luasnip")

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.confirm({ select = true })
      else
        fallback()
      end
    end),                                               -- 表示中なら確定 / それ以外は通常の Tab
    ["<C-e>"] = cmp.mapping(function(fallback)
      if cmp.visible() then cmp.abort() else fallback() end
    end),                                               -- 閉じる / 行末へ
  }),
  sources = cmp.config.sources(
    {
      { name = "nvim_lsp" },  -- LSP からの補完（最優先）
      { name = "luasnip" },   -- スニペット
    },
    {
      { name = "buffer" },    -- バッファ内の単語（LSP候補がない場合）
      { name = "path" },      -- ファイルパス
    }
  ),
})
