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
  for _, name in ipairs({ "theme-colors.json", "terminal-colors.json" }) do
    local file = io.open(config_directory() .. "/" .. name, "r")
    if file then
      local data = file:read("*a")
      file:close()
      local ok, result = pcall(vim.json.decode, data)
      if ok and type(result) == "table" then
        local extended = name == "theme-colors.json"
        local colors = extended and result.version == 1 and result.colors or (not extended and result)
        if type(colors) == "table" then
          local valid = true
          for key in pairs(fallback) do
            if type(colors[key]) ~= "string" or not colors[key]:match("^#%x%x%x%x%x%x$") then
              valid = false
            end
          end
          for _, key in ipairs({ "muted", "raised", "selected", "tile", "divider" }) do
            if colors[key] ~= nil and (type(colors[key]) ~= "string" or not colors[key]:match("^#%x%x%x%x%x%x$")) then
              valid = false
            end
          end
          if valid then
            if extended and type(result.ansi) == "table" and #result.ansi == 16 then
              local all_valid = true
              for _, color in ipairs(result.ansi) do
                if type(color) ~= "string" or not color:match("^#%x%x%x%x%x%x$") then
                  all_valid = false
                end
              end
              if all_valid then colors.ansi = result.ansi end
            end
            return colors
          end
        end
      end
    end
  end
  return fallback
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
  local raised = colors.raised or mix(colors.frame, colors.foreground, 0.07)
  local selected = colors.selected or mix(colors.frame, colors.accent, 0.20)
  local muted = colors.muted or mix(colors.foreground, colors.frame, 0.45)
  local ansi = colors.ansi or {}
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
    String = { fg = ansi[3] or mix(colors.foreground, colors.accent, 0.32) },
    Identifier = { fg = colors.foreground },
    Function = { fg = ansi[5] or colors.accent },
    Statement = { fg = colors.accent, bold = true },
    Type = { fg = mix(colors.foreground, colors.accent, 0.55) },
    Special = { fg = colors.accent },
    Directory = { fg = colors.accent },
    Title = { fg = colors.accent, bold = true },
    ErrorMsg = { fg = "#ff8080" },
    WarningMsg = { fg = "#e5c89d" },
    DiagnosticError = { fg = ansi[2] or "#ff8080" },
    DiagnosticWarn = { fg = ansi[4] or "#e5c89d" },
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
    if not error and (not filename or filename == "terminal-colors.json" or filename == "theme-colors.json")
      and vim.g.colors_name == "myarch" then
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
