-- Standalone development profile for installations without LazyVim plugins.
vim.opt.termguicolors = true
vim.cmd.colorscheme("myarch")
require("myarch.theme").watch()

local server = "/usr/lib/qt6/bin/qmlls"
if vim.fn.executable(server) == 1 then
  vim.lsp.config("qmlls", {
    cmd = { server, "-E", "--no-cmake-calls" },
    filetypes = { "qml" },
    root_markers = { ".qmlls.ini", ".git" },
  })
  vim.lsp.enable("qmlls")
end
