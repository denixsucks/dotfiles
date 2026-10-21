return {
  { "nvim-tree/nvim-web-devicons", lazy = true },

  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      notifier = { enabled = true },
      input = { enabled = true },
      indent = { enabled = true },
      picker = {
        enabled = true,
        sources = {
          files = { hidden = true, exclude = { "*.meta", "Library", "node_modules", ".git", "AssetBundles" } },
          grep = { hidden = true, exclude = { "*.meta", "Library", "node_modules", ".git", "AssetBundles" } },
        },
      },
      explorer = { enabled = true, replace_netrw = true },
      terminal = { enabled = true },
    },
    keys = {
      { "tf", function() Snacks.picker.files({ cwd = vim.fn.expand("%:p:h") }) end, desc = "Files here" },
      { "to", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "tg", function() Snacks.picker.grep() end, desc = "Grep" },
      { "<C-k>", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<C-n>", function() Snacks.explorer() end, mode = { "n", "i" }, desc = "Explorer" },
      { "<A-[>", function() Snacks.terminal.toggle(nil, { count = 1, win = { position = "bottom", height = 0.3 } }) end, mode = { "n", "t" }, desc = "Terminal below" },
      { "<A-]>", function() Snacks.terminal.toggle(nil, { count = 2, win = { position = "right", width = 0.4 } }) end, mode = { "n", "t" }, desc = "Terminal right" },
      { "<A-b>", function() Snacks.terminal.toggle(nil, { count = 3, win = { position = "float", border = "rounded" } }) end, mode = { "n", "t" }, desc = "Terminal float" },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "auto",
        component_separators = "",
        section_separators = { left = "", right = "" },
        globalstatus = true,
      },
      sections = {
        lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
        lualine_b = { "filename", "branch" },
        lualine_c = { "%=" },
        lualine_x = { "diagnostics" },
        lualine_y = { "filetype", "progress" },
        lualine_z = { { "location", separator = { right = "" }, left_padding = 2 } },
      },
      inactive_sections = {
        lualine_a = { "filename" },
        lualine_z = { "location" },
      },
    },
  },

  {
    "romgrk/barbar.nvim",
    event = "BufReadPost",
    init = function() vim.g.barbar_auto_setup = false end,
    opts = {},
    keys = {
      { "tt", "<cmd>BufferNext<cr>", desc = "Next buffer" },
      { "tr", "<cmd>BufferPrevious<cr>", desc = "Previous buffer" },
    },
  },

  { "j-hui/fidget.nvim", event = "LspAttach", opts = {} },

  {
    "vyfor/cord.nvim",
    event = "VeryLazy",
    build = ":Cord update",
    opts = {
      editor = { tooltip = "The One True Text Editor" },
    },
  },
}
