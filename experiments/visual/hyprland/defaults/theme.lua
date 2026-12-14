-- Restore the selected MyArch border colors on reload before user overrides.
-- The theme helper publishes validated colors; reading the data file directly
-- avoids watching a generated Lua module and reloading the compositor on every
-- theme change.
local config_home = os.getenv("XDG_CONFIG_HOME")
if not config_home or config_home == "" then
    config_home = (os.getenv("HOME") or "") .. "/.config"
end

-- Restore the mode published by the last accepted theme after a reload.
local colors = io.open(config_home .. "/myarchlinux/theme-colors.json", "r")
if colors then
    local data = colors:read("*a")
    colors:close()
    local mode = data:match('"mode"%s*:%s*"([a-z]+)"')
    if mode == "light" or mode == "dark" then
        hl.config({ decoration = { shadow = { enabled = mode == "dark" } } })
    end
end
local file = io.open(config_home .. "/myarchlinux/terminal-colors.json", "r")
if file then
    local data = file:read("*a")
    file:close()
    local accent = data:match('"accent"%s*:%s*"#(%x%x%x%x%x%x)"')
    local border = data:match('"border"%s*:%s*"#(%x%x%x%x%x%x)"')
    if accent and border then
        hl.config({ general = { col = {
            active_border = "rgb(" .. accent .. ")",
            inactive_border = "rgb(" .. border .. ")",
        } } })
    end
end
