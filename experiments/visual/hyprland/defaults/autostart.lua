-- Start the project bar once at compositor startup, not on every reload.
local module_dir = debug.getinfo(1, "S").source:sub(2):match("^(.*[/])") or "./"
local shell_path = module_dir .. "../../straight-bar/run_live.py"
local window_controls_path = module_dir .. "../window_controls.py"
local function quote_shell(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end
MyArch.bar_start = hl.on("hyprland.start", function()
    hl.exec_cmd(quote_shell(shell_path))
end)
MyArch.window_controls_start = hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/bin/python3 -B " .. quote_shell(window_controls_path))
end)
