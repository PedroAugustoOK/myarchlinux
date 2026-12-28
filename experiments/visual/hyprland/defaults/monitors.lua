-- Hyprland example configuration: monitors.

-- Fallback monitor configuration.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Restore the panel's confirmed scales before the personal monitor rules.
local state_home = os.getenv("XDG_STATE_HOME")
if not state_home or state_home == "" then
    state_home = assert(os.getenv("HOME")) .. "/.local/state"
end

-- The panel writes data directly so saving a scale does not reload Hyprland.
local file = io.open(state_home .. "/myarchlinux/monitor-scales", "r")
if file then
    local data = file:read("*a") or ""
    file:close()
    local scales = { ["1"] = 1, ["1.25"] = 1.25, ["1.5"] = 1.5, ["2"] = 2 }
    for line in data:gmatch("[^\n]+") do
        local connector, scale = line:match("^([A-Za-z0-9_.-]+)\t([0-9.]+)$")
        if connector and scales[scale] then
            hl.monitor({ output = connector, mode = "preferred", position = "auto", scale = scales[scale] })
        end
    end
end
