-- MyArch bindings extend and explicitly replace conflicting Hyprland defaults.
local module_dir = debug.getinfo(1, "S").source:sub(2):match("^(.*[/])") or "./"
local hypr_dir = module_dir .. "../"
local function quote_shell(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end
local application = quote_shell(hypr_dir .. "launch_default.py")
local shell_dir = hypr_dir .. "../straight-bar/"
local ipc = "quickshell ipc -p " .. quote_shell(shell_dir .. "shell.qml") .. " call "

hl.unbind("SUPER + Return")
hl.bind("SUPER + Return", hl.dsp.exec_cmd(application .. " terminal"))
hl.unbind("SUPER + W")
hl.bind("SUPER + W", hl.dsp.window.close())
hl.unbind("SUPER + T")
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))
hl.unbind("SUPER + SHIFT + B")
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd(application .. " browser"))
hl.unbind("SUPER + SHIFT + M")
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd(application .. " music"))
hl.unbind("SUPER + SHIFT + N")
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd(application .. " editor"))

hl.unbind("SUPER + SHIFT + F")
hl.bind("SUPER + SHIFT + F", hl.dsp.exec_cmd(application .. " files"))
hl.unbind("SUPER + F")
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

hl.unbind("SUPER + Space")
hl.bind("SUPER + Space", hl.dsp.exec_cmd(ipc .. "launcher toggle"))
hl.unbind("PRINT")
hl.bind("PRINT", hl.dsp.exec_cmd(quote_shell(shell_dir .. "screenshot.sh")))
hl.unbind("ALT + PRINT")
hl.bind("ALT + PRINT", hl.dsp.exec_cmd(ipc .. "recording toggle"))

-- Reserve Super+Ctrl for system configuration.
hl.unbind("SUPER + CTRL + T")
hl.bind("SUPER + CTRL + T", hl.dsp.exec_cmd(ipc .. "panel toggle themes"))
hl.unbind("SUPER + CTRL + Space")
hl.bind("SUPER + CTRL + Space", hl.dsp.exec_cmd(ipc .. "panel toggle wallpapers"))
hl.unbind("SUPER + SHIFT + Escape")
hl.bind("SUPER + SHIFT + Escape", hl.dsp.exit())
