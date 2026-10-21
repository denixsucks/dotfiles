local M = {}

M.path = vim.fn.expand("~/.config/hypr/theme/theme.json")

local clear = { "Normal", "NormalNC", "NormalFloat", "FloatBorder", "Pmenu", "SignColumn", "FoldColumn", "LineNr", "EndOfBuffer" }

local function hex(c)
  return string.format("#%02x%02x%02x", c[1], c[2], c[3])
end

local function read()
  local file = io.open(M.path, "r")
  if not file then
    return nil
  end
  local text = file:read("*a")
  file:close()
  local ok, data = pcall(vim.json.decode, text)
  return ok and type(data) == "table" and data or nil
end

local function paint()
  local set, get = vim.api.nvim_set_hl, vim.api.nvim_get_hl
  for _, group in ipairs(clear) do
    local hl = get(0, { name = group, link = false })
    hl.bg = nil
    set(0, group, hl)
  end
  local c = M.data and M.data.colors
  if not (c and c.accent) then
    return
  end
  local accent, on = hex(c.accent), hex(c.onAccent or { 0, 0, 0 })
  set(0, "CursorLineNr", { fg = accent, bold = true })
  set(0, "FloatBorder", { fg = accent })
  set(0, "FloatTitle", { fg = accent, bold = true })
  set(0, "CurSearch", { fg = on, bg = accent, bold = true })
  set(0, "IncSearch", { fg = on, bg = accent, bold = true })
  set(0, "PmenuSel", { fg = on, bg = accent })
  set(0, "SnacksIndentScope", { fg = accent })
  set(0, "SnacksDashboardHeader", { fg = accent })
  set(0, "SnacksDashboardIcon", { fg = accent })
  set(0, "SnacksDashboardKey", { fg = accent, bold = true })
end

function M.apply()
  M.data = read()
  local scheme = M.data and M.data.nvim or "default"
  local surface = M.data and M.data.colors and M.data.colors.surface
  if surface then
    local luma = 0.2126 * surface[1] + 0.7152 * surface[2] + 0.0722 * surface[3]
    vim.o.background = luma > 140 and "light" or "dark"
  end
  if not pcall(vim.cmd.colorscheme, scheme) then
    vim.o.background = "dark"
    vim.cmd.colorscheme("default")
  end
  return vim.g.colors_name
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = paint })

return M
