-- MyArch colors are generated from the same validated palette used by Foot.
local M = {}
local uv = vim.uv
local fallback = {
  foreground = "#e9e1f1",
  frame = "#1d1b25",
  accent = "#cbb8f4",
  border = "#51485f",
}

local function config_directory()
  local xdg = vim.env.XDG_CONFIG_HOME
  return (xdg and xdg ~= "" and xdg or (vim.env.HOME .. "/.config")) .. "/myarchlinux"
end

local function palette()
  local file = io.open(config_directory() .. "/terminal-colors.json", "r")
  if not file then
    return fallback
  end
  local data = file:read("*a")
  file:close()
  local ok, result = pcall(vim.json.decode, data)
  if not ok or type(result) ~= "table" then
    return fallback
  end
  for key in pairs(fallback) do
    if type(result[key]) ~= "string" or not result[key]:match("^#%x%x%x%x%x%x$") then
      return fallback
    end
  end
  return result
end

local function mix(first, second, weight)
  local components = {}
  for index = 2, 6, 2 do
    local a = tonumber(first:sub(index, index + 1), 16)
    local b = tonumber(second:sub(index, index + 1), 16)
    components[#components + 1] = math.floor(a * (1 - weight) + b * weight + 0.5)
  end
  return string.format("#%02x%02x%02x", unpack(components))
end

function M.apply()
  local colors = palette()
  local raised = mix(colors.frame, colors.foreground, 0.07)
  local selected = mix(colors.frame, colors.accent, 0.20)
  local muted = mix(colors.foreground, colors.frame, 0.45)
  vim.o.background = "dark"
  vim.cmd("highlight clear")
  if vim.g.syntax_on then
    vim.cmd("syntax reset")
  end
  vim.g.colors_name = "myarch"
  local groups = {
    Normal = { fg = colors.foreground, bg = colors.frame },
    NormalNC = { fg = colors.foreground, bg = colors.frame },
    NormalFloat = { fg = colors.foreground, bg = raised },
    FloatBorder = { fg = colors.accent, bg = raised },
    CursorLine = { bg = raised },
    CursorLineNr = { fg = colors.accent, bold = true },
    LineNr = { fg = muted },
    SignColumn = { fg = muted, bg = colors.frame },
    Visual = { bg = selected },
    Search = { fg = colors.frame, bg = colors.accent },
    IncSearch = { fg = colors.frame, bg = colors.foreground },
    Pmenu = { fg = colors.foreground, bg = raised },
    PmenuSel = { fg = colors.frame, bg = colors.accent },
    StatusLine = { fg = colors.foreground, bg = raised },
    StatusLineNC = { fg = muted, bg = colors.frame },
    WinSeparator = { fg = colors.border, bg = colors.frame },
    Comment = { fg = muted, italic = true },
    Constant = { fg = colors.accent },
    String = { fg = mix(colors.foreground, colors.accent, 0.32) },
    Identifier = { fg = colors.foreground },
    Function = { fg = colors.accent },
    Statement = { fg = colors.accent, bold = true },
    Type = { fg = mix(colors.foreground, colors.accent, 0.55) },
    Special = { fg = colors.accent },
    Directory = { fg = colors.accent },
    Title = { fg = colors.accent, bold = true },
    ErrorMsg = { fg = "#ff8080" },
    WarningMsg = { fg = "#e5c89d" },
    DiagnosticError = { fg = "#ff8080" },
    DiagnosticWarn = { fg = "#e5c89d" },
    DiagnosticInfo = { fg = colors.accent },
    DiagnosticHint = { fg = muted },
    NeoTreeNormal = { fg = colors.foreground, bg = colors.frame },
    NeoTreeNormalNC = { fg = colors.foreground, bg = colors.frame },
    NeoTreeDirectoryName = { fg = colors.foreground },
    NeoTreeDirectoryIcon = { fg = colors.accent },
    NeoTreeRootName = { fg = colors.accent, bold = true },
    NeoTreeCursorLine = { bg = raised },
  }
  for name, attributes in pairs(groups) do
    vim.api.nvim_set_hl(0, name, attributes)
  end
end

function M.watch()
  if M.watcher then
    return
  end
  local directory = config_directory()
  vim.fn.mkdir(directory, "p")
  local watcher = uv.new_fs_event()
  if not watcher then
    return
  end
  local ok, err = watcher:start(directory, {}, vim.schedule_wrap(function(error, filename)
    if not error and (not filename or filename == "terminal-colors.json") and vim.g.colors_name == "myarch" then
      vim.cmd.colorscheme("myarch")
    end
  end))
  if not ok then
    watcher:close()
    vim.notify("MyArch theme watcher: " .. tostring(err), vim.log.levels.WARN)
    return
  end
  M.watcher = watcher
  vim.api.nvim_create_autocmd("VimLeavePre", {
    once = true,
    callback = function()
      watcher:stop()
      watcher:close()
      M.watcher = nil
    end,
  })
end

return M
