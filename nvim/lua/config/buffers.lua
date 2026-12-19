local M = {}

local function is_included(buf)
  if not vim.api.nvim_buf_is_loaded(buf) then return false end
  if not vim.bo[buf].buflisted then return false end

  local bt = vim.bo[buf].buftype
  if bt ~= "" and bt ~= "acwrite" and bt ~= "terminal" then return false end

  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then return false end

  if vim.bo[buf].filetype == "neo-tree" then return false end
  if bt == "terminal" and name:match("claude") then return false end

  return true
end

-- タブライン表示と <Tab> / <S-Tab> 移動で共通利用する対象バッファ一覧（番号昇順）
function M.list()
  local bufs = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if is_included(buf) then
      table.insert(bufs, buf)
    end
  end
  table.sort(bufs)
  return bufs
end

return M
