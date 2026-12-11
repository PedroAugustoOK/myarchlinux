return {
  { "LazyVim/LazyVim", opts = { colorscheme = "myarch" } },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = { mason = false },
        pyright = { mason = false },
        ruff = { mason = false },
        jsonls = { mason = false },
        yamlls = { mason = false },
        qmlls = {
          mason = false,
          cmd = { "/usr/lib/qt6/bin/qmlls", "-E", "--no-cmake-calls" },
          root_markers = { ".qmlls.ini", ".git" },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { python = { "ruff_format" } } },
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- These tools are supplied by Arch; install other tools intentionally.
      opts.ensure_installed = {}
    end,
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = { automatic_installation = false },
  },
}
