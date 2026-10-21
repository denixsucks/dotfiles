local parsers = { "c", "cpp", "c_sharp", "lua", "vim", "vimdoc", "query", "rust", "go", "python", "bash", "json", "markdown", "markdown_inline", "glsl", "hlsl" }

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      local installed = ts.get_installed()
      local missing = vim.tbl_filter(function(p) return not vim.list_contains(installed, p) end, parsers)
      if #missing > 0 then
        ts.install(missing)
      end
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
          if ok and stats and stats.size > 100 * 1024 then
            return
          end
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },

  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

  {
    "kevinhwang91/nvim-ufo",
    dependencies = { "kevinhwang91/promise-async" },
    event = "BufReadPost",
    opts = {},
    keys = {
      { "zR", function() require("ufo").openAllFolds() end, desc = "Open all folds" },
      { "zM", function() require("ufo").closeAllFolds() end, desc = "Close all folds" },
    },
  },

  { "lewis6991/gitsigns.nvim", event = "BufReadPre", opts = {} },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<C-x>", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
    },
  },
}
