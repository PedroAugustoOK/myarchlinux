return {
  { "LazyVim/LazyVim", opts = { colorscheme = "myarch" } },
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { lua_ls = { mason = false } } },
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Lua tools are supplied by Arch; install other tools intentionally.
      opts.ensure_installed = {}
    end,
  },
}
