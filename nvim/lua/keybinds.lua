local map = vim.keymap.set
local silent = { silent = true }

map({ "n", "i" }, "<C-z>", "<cmd>undo<cr>", silent)
map({ "n", "i" }, "<C-r>", "<cmd>redo<cr>", silent)
map({ "n", "i" }, "<C-s>", "<cmd>silent write<cr>", silent)
map({ "n", "i" }, "<A-Up>", "<cmd>silent! move .-2<cr>", silent)
map({ "n", "i" }, "<A-Down>", "<cmd>silent! move .+1<cr>", silent)
map("v", "<A-Up>", ":<C-u>silent! '<,'>move '<-2<cr>gv", silent)
map("v", "<A-Down>", ":<C-u>silent! '<,'>move '>+1<cr>gv", silent)
map("v", "<RightMouse>", "y", silent)

for _, key in ipairs({ "<C-_>", "<C-/>" }) do
  map("n", key, "gcc", { remap = true, silent = true })
  map("v", key, "gc", { remap = true, silent = true })
  map("i", key, "<cmd>normal gcc<cr>", silent)
end

vim.api.nvim_create_autocmd("TermOpen", {
  callback = function(args)
    local opts = { buffer = args.buf }
    map("t", "<esc>", [[<C-\><C-n>]], opts)
    map("t", "jk", [[<C-\><C-n>]], opts)
    map("t", "<C-h>", [[<cmd>wincmd h<cr>]], opts)
    map("t", "<C-j>", [[<cmd>wincmd j<cr>]], opts)
    map("t", "<C-k>", [[<cmd>wincmd k<cr>]], opts)
    map("t", "<C-l>", [[<cmd>wincmd l<cr>]], opts)
    map("t", "<C-w>", [[<C-\><C-n><C-w>]], opts)
  end,
})
