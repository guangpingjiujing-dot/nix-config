vim.cmd.colorscheme("github_light_colorblind")

-- リンク元である DiffAdd / DiffChange / DiffDelete の文字色(fg)だけを消す
for _, group in ipairs({ "DiffAdd", "DiffChange", "DiffDelete" }) do
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  hl.fg = nil
  vim.api.nvim_set_hl(0, group, hl)
end
