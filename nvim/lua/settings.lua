local opt = vim.opt

vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH

opt.number = true
opt.cursorline = true
opt.wrap = false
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
opt.splitkeep = "screen"
opt.undofile = true
opt.confirm = true
opt.laststatus = 3
opt.signcolumn = "yes"
opt.updatetime = 250
opt.timeoutlen = 400
opt.scrolloff = 6
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.ignorecase = true
opt.smartcase = true
opt.pumheight = 12
opt.winborder = "rounded"
opt.list = true
opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" }
opt.fillchars = { eob = " ", fold = " ", foldopen = "", foldclose = "", foldsep = " ", diff = "╱" }
opt.shortmess:append("I")
opt.guicursor:append("i:blinkwait700-blinkon400-blinkoff250")

opt.foldcolumn = "0"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

if vim.uv.os_uname().sysname ~= "Linux" then
  opt.shell = "powershell"
  opt.shellcmdflag = "-command"
  opt.shellquote = "\""
  opt.shellxquote = ""
end
