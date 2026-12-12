-- MyArch session entry point. Never copy the defaults into the user's tree.
local config_path = debug.getinfo(1, "S").source:sub(2)
local config_dir = config_path:match("^(.*[/])") or "./"
local categories = {
    "envs", "monitors", "input", "workspaces",
    "looknfeel", "design", "animations", "layers", "windows",
    "theme", "bindings", "autostart",
}

-- Rule and event handles let personal modules disable an additive default.
MyArch = {}
for _, name in ipairs(categories) do
    require(config_dir .. "defaults/" .. name)
end
-- The pop handler is a system module, not a new personal configuration category.
require(config_dir .. "window-pop")

-- Record the theme colors before applying personal changes. The running shell
-- must also respect a personal border when it reapplies a palette after login.
local function border(key)
    local value = hl.get_config("general.col." .. key)
    return value.angle .. ":" .. table.concat(value.colors, ",")
end
local active, inactive = border("active_border"), border("inactive_border")

local config_home = os.getenv("XDG_CONFIG_HOME")
if not config_home or config_home == "" then
    config_home = assert(os.getenv("HOME")) .. "/.config"
end
local function load_personal(name)
    local module = config_home .. "/hypr/" .. name
    local file, message, errno = io.open(module .. ".lua", "r")
    if file then
        file:close()
        require(module)
    elseif errno ~= 2 then
        error(message)
    end
end

-- Explicit names only. Never import an unrelated standalone hyprland.lua.
for _, name in ipairs(categories) do
    load_personal(name)
end
load_personal("myarch")

MyArch.keep_active_border = MyArch.keep_active_border or border("active_border") ~= active
MyArch.keep_inactive_border = MyArch.keep_inactive_border or border("inactive_border") ~= inactive
