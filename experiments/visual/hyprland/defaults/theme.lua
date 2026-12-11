-- Restore the selected MyArch border colors on reload before user overrides.
-- The theme helper publishes validated colors; reading the data file directly
-- avoids watching a generated Lua module and reloading the compositor on every
-- theme change.
local config_home = os.getenv("XDG_CONFIG_HOME")
if not config_home or config_home == "" then
    config_home = (os.getenv("HOME") or "") .. "/.config"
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
