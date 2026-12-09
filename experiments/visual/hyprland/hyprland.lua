-- Start MyArch from this standalone configuration.
local config_path = debug.getinfo(1, "S").source:sub(2)
local config_directory = config_path:match("^(.*[/])") or "./"
local bar_directory = config_directory .. "../straight-bar"

local function quote_shell(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end

local ipc = "quickshell ipc -p " .. quote_shell(bar_directory .. "/shell.qml") .. " call "

hl.on("hyprland.start", function()
    hl.exec_cmd(quote_shell(bar_directory .. "/run_live.py"))
end)

hl.bind("SUPER + Return", hl.dsp.exec_cmd(quote_shell(bar_directory .. "/myarch-foot.py")))
hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus"))
hl.bind("SUPER + Space", hl.dsp.exec_cmd(ipc .. "launcher toggle"))
hl.bind("PRINT", hl.dsp.exec_cmd(quote_shell(bar_directory .. "/screenshot.sh")))
hl.bind("ALT + PRINT", hl.dsp.exec_cmd(ipc .. "recording toggle"))

-- Reserve Super+Ctrl for system configuration.
hl.bind("SUPER + CTRL + T", hl.dsp.exec_cmd(ipc .. "panel toggle themes"))
hl.bind("SUPER + CTRL + Space", hl.dsp.exec_cmd(ipc .. "panel toggle wallpapers"))

hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + SHIFT + Escape", hl.dsp.exit())

for _, direction in ipairs({ "left", "right", "up", "down" }) do
    hl.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }))
end

for workspace = 1, 9 do
    hl.bind("SUPER + " .. workspace, hl.dsp.focus({ workspace = workspace }))
    hl.bind("SUPER + SHIFT + " .. workspace, hl.dsp.window.move({ workspace = workspace }))
end
