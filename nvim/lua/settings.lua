local opt = vim.opt

opt.hidden = true
opt.number = true
opt.cursorline = true
opt.wrap = false
opt.termguicolors = true
opt.showmode = false
opt.mouse = "a"
opt.expandtab = false
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.copyindent = true
opt.preserveindent = true
opt.splitright = true
opt.splitbelow = true
opt.undofile = true
opt.laststatus = 3
opt.signcolumn = "yes"
opt.updatetime = 250
opt.scrolloff = 6
opt.ignorecase = true
opt.smartcase = true
opt.guicursor:append("i:blinkwait700-blinkon400-blinkoff250")

opt.foldcolumn = "0"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

opt.background = "dark"

local function transparent()
  for _, group in ipairs({ "Normal", "NormalFloat", "FloatBorder", "Pmenu", "SignColumn" }) do
    vim.api.nvim_set_hl(0, group, { bg = "none" })
  end
end
transparent()
vim.api.nvim_create_autocmd("ColorScheme", { callback = transparent })

if vim.uv.os_uname().sysname ~= "Linux" then
  opt.shell = "powershell"
  opt.shellcmdflag = "-command"
  opt.shellquote = "\""
  opt.shellxquote = ""
end
