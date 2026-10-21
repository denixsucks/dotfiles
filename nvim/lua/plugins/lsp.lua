return {
  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = {
      registries = {
        "github:mason-org/mason-registry",
        "github:Crashdummyy/mason-registry",
      },
      ui = {
        border = "rounded",
        icons = { package_installed = "", package_pending = "", package_uninstalled = "" },
      },
    },
  },

  { "neovim/nvim-lspconfig", lazy = false },

  { "seblyng/roslyn.nvim", ft = "cs", opts = {} },
}
