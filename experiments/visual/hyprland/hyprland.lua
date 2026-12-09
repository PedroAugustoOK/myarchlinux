-- MyArch configuration entry point. The user-owned override loads last.
local config_path = debug.getinfo(1, "S").source:sub(2)
local config_dir = config_path:match("^(.*[/])") or "./"

for _, name in ipairs({"defaults", "envs", "monitors", "input", "looknfeel", "layers", "bindings", "autostart"}) do
    require(config_dir .. "defaults/" .. name)
end
require(config_dir .. "myarch/theme")
require(config_dir .. "myarch/bindings")
require(config_dir .. "myarch/autostart")

local config_home = os.getenv("XDG_CONFIG_HOME")
if not config_home or config_home == "" then
    config_home = (os.getenv("HOME") or "") .. "/.config"
end
local user_path = config_home .. "/hypr/myarch.lua"
local file, message, errno = io.open(user_path, "r")
if file then
    file:close()
    require(user_path:sub(1, -5))
elseif errno ~= 2 then
    error("Cannot read MyArch user configuration: " .. (message or "unknown error"))
end
