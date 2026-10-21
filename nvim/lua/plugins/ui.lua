local exclude = { "*.meta", "Library", "node_modules", ".git", "AssetBundles" }

return {
  { "nvim-tree/nvim-web-devicons", lazy = true },

  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      notifier = { enabled = true, style = "compact" },
      input = { enabled = true },
      indent = { enabled = true },
      scroll = { enabled = true },
      words = { enabled = true },
      statuscolumn = { enabled = true, folds = { open = true, git_hl = true } },
      explorer = { enabled = true, replace_netrw = true },
      terminal = { enabled = true },
      picker = {
        enabled = true,
        sources = {
          files = { hidden = true, exclude = exclude },
          grep = { hidden = true, exclude = exclude },
        },
      },
      dashboard = {
        enabled = true,
        preset = {
          header = [[
         ／l、
       （ﾟ､ ｡ ７
         l  ~ヽ
         じしf_,)ノ

      n e o v i m]],
          keys = {
            { icon = " ", key = "f", desc = "Find file", action = ":lua Snacks.picker.files()" },
            { icon = " ", key = "r", desc = "Recent files", action = ":lua Snacks.picker.recent()" },
            { icon = " ", key = "g", desc = "Grep", action = ":lua Snacks.picker.grep()" },
            { icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
            { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
            { icon = "󰒲 ", key = "l", desc = "Plugins", action = ":Lazy" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header", padding = 2 },
          { section = "keys", gap = 1, padding = 2 },
          { section = "recent_files", icon = " ", title = "Recent", indent = 2, padding = 2, limit = 6 },
          { section = "startup" },
        },
      },
    },
    keys = {
      { "tf", function() Snacks.picker.files({ cwd = vim.fn.expand("%:p:h") }) end, desc = "Files here" },
      { "to", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "tg", function() Snacks.picker.grep() end, desc = "Grep" },
      { "tb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<C-k>", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<C-n>", function() Snacks.explorer() end, desc = "Explorer" },
      { "<A-[>", function() Snacks.terminal.toggle(nil, { count = 1, win = { position = "bottom", height = 0.3 } }) end, mode = { "n", "t" }, desc = "Terminal below" },
      { "<A-]>", function() Snacks.terminal.toggle(nil, { count = 2, win = { position = "right", width = 0.4 } }) end, mode = { "n", "t" }, desc = "Terminal right" },
      { "<A-b>", function() Snacks.terminal.toggle(nil, { count = 3, win = { position = "float", border = "rounded" } }) end, mode = { "n", "t" }, desc = "Terminal float" },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        component_separators = "",
        section_separators = { left = "", right = "" },
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { { "mode", icon = "", separator = { left = "" }, padding = { left = 1, right = 1 } } },
        lualine_b = {
          { "branch", icon = "" },
          { "diff", symbols = { added = " ", modified = " ", removed = " " } },
        },
        lualine_c = {
          "%=",
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { "filename", path = 1, symbols = { modified = "", readonly = "", unnamed = "[no name]" } },
        },
        lualine_x = {
          { "diagnostics", symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " } },
        },
        lualine_y = { { "lsp_status", icon = "" }, "progress" },
        lualine_z = { { "location", separator = { right = "" }, padding = { left = 1, right = 1 } } },
      },
    },
  },

  {
    "romgrk/barbar.nvim",
    event = "BufReadPost",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    init = function() vim.g.barbar_auto_setup = false end,
    opts = {
      animation = true,
      insert_at_end = true,
      icons = {
        buffer_index = false,
        filetype = { enabled = true },
        separator = { left = "▎", right = "" },
        separator_at_end = false,
        button = "",
        modified = { button = "" },
        pinned = { button = "", filename = true },
      },
    },
    keys = {
      { "tt", "<cmd>BufferNext<cr>", desc = "Next buffer" },
      { "tr", "<cmd>BufferPrevious<cr>", desc = "Previous buffer" },
      { "tq", "<cmd>BufferClose<cr>", desc = "Close buffer" },
    },
  },

  { "j-hui/fidget.nvim", event = "LspAttach", opts = { notification = { window = { winblend = 0 } } } },

  {
    "vyfor/cord.nvim",
    event = "VeryLazy",
    build = ":Cord update",
    opts = {
      editor = { tooltip = "The One True Text Editor" },
    },
  },
}
