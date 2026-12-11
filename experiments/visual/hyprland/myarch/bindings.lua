-- MyArch bindings. The user-owned override is loaded afterward.
local module_dir = debug.getinfo(1, "S").source:sub(2):match("^(.*[/])") or "./"
local hypr_dir = module_dir .. "../"
local function quote_shell(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end
local application = quote_shell(hypr_dir .. "launch_default.py")
local shell_dir = hypr_dir .. "../straight-bar/"
local ipc = "quickshell ipc -p " .. quote_shell(shell_dir .. "shell.qml") .. " call "

hl.bind("SUPER + Return", hl.dsp.exec_cmd(application .. " terminal"))
hl.bind("SUPER + W", hl.dsp.window.close())
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd(application .. " browser"))
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd(application .. " music"))
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd(application .. " editor"))

hl.bind("SUPER + SHIFT + F", hl.dsp.exec_cmd(application .. " files"))
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

hl.bind("SUPER + Space", hl.dsp.exec_cmd(ipc .. "launcher toggle"))
hl.bind("SUPER + ALT + Space", hl.dsp.exec_cmd(ipc .. "panel toggle archMenu"))
hl.bind("PRINT", hl.dsp.exec_cmd(quote_shell(shell_dir .. "screenshot.sh")))
hl.bind("ALT + PRINT", hl.dsp.exec_cmd(ipc .. "recording toggle"))

-- Output and display level keys show feedback through the shell when available.
-- The helper falls back to the original tools if the shell is unavailable.
local level_control = quote_shell(hypr_dir .. "level_control.py")
for key, action in pairs({
    XF86AudioRaiseVolume = "volume-up",
    XF86AudioLowerVolume = "volume-down",
    XF86AudioMute = "volume-mute",
    XF86MonBrightnessUp = "brightness-up",
    XF86MonBrightnessDown = "brightness-down",
}) do
    hl.bind(key, hl.dsp.exec_cmd("/usr/bin/python3 " .. level_control .. " " .. action),
        { locked = true, repeating = true })
end

-- Reserve Super+Ctrl for system configuration.
hl.bind("SUPER + CTRL + T", hl.dsp.exec_cmd(ipc .. "panel toggle themes"))
hl.bind("SUPER + CTRL + Space", hl.dsp.exec_cmd(ipc .. "panel toggle wallpapers"))
hl.bind("SUPER + SHIFT + Escape", hl.dsp.exit())

-- Keyboard focus and numbered workspaces.
for _, direction in ipairs({"left", "right", "up", "down"}) do
    hl.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }))
    hl.bind("SUPER + SHIFT + " .. direction, hl.dsp.window.swap({ direction = direction }))
end
for workspace = 1, 10 do
    local key = workspace % 10 -- Workspace 10 uses the 0 key.
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

-- Distinct workspace and Dwindle operations from the original configuration.
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind("SUPER + J", hl.dsp.layout("togglesplit"))
hl.bind("SUPER + P", hl.dsp.window.pseudo())
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Pointer window manipulation.
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Hardware microphone and playback keys.
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
