-- MyArch bindings. The user-owned override is loaded afterward.
local module_dir = debug.getinfo(1, "S").source:sub(2):match("^(.*[/])") or "./"
local hypr_dir = module_dir .. "../"
local function quote_shell(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end
local application = quote_shell(hypr_dir .. "launch_default.py")
local shell_dir = hypr_dir .. "../straight-bar/"
local ipc = "quickshell ipc -p " .. quote_shell(shell_dir .. "shell.qml") .. " call "

-- Descriptions travel with the registered binding and are safe to show in the
-- shortcuts window. User bindings without descriptions remain unidentified.
local function bind(keys, action, description, options)
    options = options or {}
    options.description = description
    hl.bind(keys, action, options)
end

bind("SUPER + Return", hl.dsp.exec_cmd(application .. " terminal"), "Abrir terminal")
bind("SUPER + W", hl.dsp.window.close(), "Fechar janela")
bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }), "Alternar janela flutuante")
bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("/usr/bin/python3 -S " .. quote_shell(shell_dir .. "btop_theme.py")), "Abrir btop")
bind("SUPER + SHIFT + B", hl.dsp.exec_cmd(application .. " browser"), "Abrir navegador")
bind("SUPER + SHIFT + M", hl.dsp.exec_cmd(application .. " music"), "Abrir aplicativo de música")
bind("SUPER + SHIFT + N", hl.dsp.exec_cmd(application .. " editor"), "Abrir editor de texto")
bind("SUPER + SHIFT + F", hl.dsp.exec_cmd(application .. " files"), "Abrir gerenciador de arquivos")
bind("SUPER + O", hl.dsp.exec_cmd(quote_shell(hypr_dir .. "window-pop.sh")), "Destacar e fixar janela")
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Alternar tela cheia")
bind("SUPER + Space", hl.dsp.exec_cmd(ipc .. "launcher toggle"), "Abrir aplicativos")
bind("SUPER + ALT + Space", hl.dsp.exec_cmd(ipc .. "panel toggle archMenu"), "Abrir menu central")
bind("SUPER + Escape", hl.dsp.exec_cmd(ipc .. "panel toggle session"), "Abrir menu do sistema")
bind("PRINT", hl.dsp.exec_cmd(quote_shell(shell_dir .. "screenshot.sh")), "Capturar tela")
bind("ALT + PRINT", hl.dsp.exec_cmd(ipc .. "recording toggle"), "Iniciar ou parar gravação")
bind("SUPER + comma", hl.dsp.exec_cmd(ipc .. "notifications act"), "Agir na última notificação")
bind("SUPER + SHIFT + comma", hl.dsp.exec_cmd(ipc .. "notifications dismissAll"), "Fechar notificações visíveis")
bind("SUPER + CTRL + comma", hl.dsp.exec_cmd(ipc .. "notifications keyboard"), "Abrir notificações pelo teclado")
bind("SUPER + ALT + comma", hl.dsp.exec_cmd(ipc .. "notifications dismissOne"), "Fechar última notificação")
bind("SUPER + SHIFT + ALT + comma", hl.dsp.exec_cmd(ipc .. "notifications showHistory"), "Abrir histórico de notificações")
bind("SUPER + CTRL + ALT + comma", hl.dsp.exec_cmd(ipc .. "notifications toggleQuiet"), "Alternar não perturbe")

do
    local level_control = "/usr/bin/python3 -S " .. quote_shell(hypr_dir .. "level_control.py") .. " "
    local hold_delay = 240
    local held_key, held_action, repeat_interval
    local media_timer

    -- Reuse the compositor's pressed state, including key release and device removal.
    if hl.is_key_down and hl.timer and hl.get_current_submap then
        media_timer = hl.timer(function()
            if not hl.is_key_down(held_key) or hl.get_current_submap() ~= "" then
                media_timer:set_enabled(false)
                return
            end
            hl.dispatch(held_action)
            media_timer:set_timeout(repeat_interval)
        end, { timeout = hold_delay, type = "repeat" })
        media_timer:set_enabled(false)
    end

    for key, data in pairs({
        XF86AudioRaiseVolume = {"volume-up", "Aumentar volume"},
        XF86AudioLowerVolume = {"volume-down", "Diminuir volume"},
        XF86MonBrightnessUp = {"brightness-up", "Aumentar brilho"},
        XF86MonBrightnessDown = {"brightness-down", "Diminuir brilho"},
    }) do
        local action = hl.dsp.exec_cmd(level_control .. data[1])
        if media_timer then
            bind(key, function()
                hl.dispatch(action)
                local rate = hl.get_config("input.repeat_rate")
                if rate <= 0 then
                    media_timer:set_enabled(false)
                    return
                end
                held_key, held_action = key, action
                repeat_interval = math.floor(1000 / rate)
                local delay = hl.get_config("input.repeat_delay")
                media_timer:set_timeout(math.max(1, math.min(hold_delay, delay)))
            end, data[2], { locked = true })
        else
            bind(key, action, data[2], { locked = true, repeating = true })
        end
    end
    bind("XF86AudioMute", hl.dsp.exec_cmd(level_control .. "volume-mute"), "Alternar mudo", { locked = true })
end

bind("SUPER + CTRL + C", hl.dsp.exec_cmd(ipc .. "panel toggle capture"), "Abrir menu de captura")
bind("XF86KbdBrightnessUp", hl.dsp.exec_cmd(ipc .. "power run kbd-up"), "Aumentar luz do teclado", { locked = true, repeating = true })
bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd(ipc .. "power run kbd-down"), "Reduzir luz do teclado", { locked = true, repeating = true })
bind("XF86KbdLightOnOff", hl.dsp.exec_cmd(ipc .. "power run kbd-toggle"), "Alternar luz do teclado", { locked = true })
bind("SUPER + CTRL + P", hl.dsp.exec_cmd(ipc .. "panel toggle energy"), "Energia e bateria")
bind("SUPER + CTRL + L", hl.dsp.exec_cmd("python3 " .. quote_shell(shell_dir .. "power.py") .. " lock"), "Bloquear sessão")
bind("SUPER + CTRL + I", hl.dsp.exec_cmd(ipc .. "power run awake"), "Alternar manter acordado")
bind("SUPER + CTRL + K", hl.dsp.exec_cmd(ipc .. "panel toggle shortcuts"), "Mostrar atalhos de teclado")
bind("SUPER + CTRL + T", hl.dsp.exec_cmd(ipc .. "panel toggle themes"), "Escolher tema")
bind("SUPER + CTRL + Space", hl.dsp.exec_cmd(ipc .. "panel toggle wallpapers"), "Escolher papel de parede")
bind("SUPER + SHIFT + Escape", hl.dsp.exit(), "Sair da sessão")

local directions = { left = "esquerda", right = "direita", up = "cima", down = "baixo" }
for _, direction in ipairs({"left", "right", "up", "down"}) do
    bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }), "Focar janela: " .. directions[direction])
    bind("SUPER + SHIFT + " .. direction, hl.dsp.window.swap({ direction = direction }), "Trocar janela para " .. directions[direction])
end
for workspace = 1, 10 do
    local key = workspace % 10 -- Workspace 10 uses the 0 key.
    bind("SUPER + " .. key, hl.dsp.focus({ workspace = workspace }), "Ir para área de trabalho " .. workspace)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }), "Mover janela para área de trabalho " .. workspace)
end

-- Cycle the active monitor's numbered workspaces, including the 10→1 wrap.
local function cycle_workspace(direction)
    local monitor = hl.get_active_monitor()
    if not monitor or not monitor.active_workspace then
        return
    end
    local current = monitor.active_workspace.id
    local target = ((current - 1 + direction) % 10) + 1
    hl.dispatch(hl.dsp.focus({ workspace = tostring(target) }))
end
MyArch.cycle_workspace = cycle_workspace
bind("SUPER + Page_Up", function() cycle_workspace(-1) end, "Área de trabalho anterior (1–10)")
bind("SUPER + Page_Down", function() cycle_workspace(1) end, "Próxima área de trabalho (1–10)")
-- XKB keypad 9/3 positions work with Num Lock either on or off.
bind("SUPER + code:81", function() cycle_workspace(-1) end, "Área anterior (Page Up numérico)")
bind("SUPER + code:89", function() cycle_workspace(1) end, "Próxima área (Page Down numérico)")

bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"), "Alternar área de trabalho especial")
bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }), "Mover janela para área especial")
bind("SUPER + J", hl.dsp.layout("togglesplit"), "Alternar divisão das janelas")
bind("SUPER + P", hl.dsp.window.pseudo(), "Alternar pseudo-tiling")
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Próxima área de trabalho")
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Área de trabalho anterior")
bind("SUPER + mouse:272", hl.dsp.window.drag(), "Arrastar janela", { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "Redimensionar janela", { mouse = true })
bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    "Alternar mudo do microfone", { locked = true, repeating = true })
bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), "Próxima faixa", { locked = true })
bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), "Reproduzir ou pausar", { locked = true })
bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), "Reproduzir ou pausar", { locked = true })
bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), "Faixa anterior", { locked = true })


-- Applications can override this table from ~/.config/hypr/bindings.lua.
MyArch.terminal_classes = { foot = true, ["footclient"] = true, kitty = true,
    Alacritty = true, Ghostty = true, ["org.wezfurlong.wezterm"] = true,
    ["com.mitchellh.ghostty"] = true }
local function universal_key(key, terminal_shift)
    local window = hl.get_active_window()
    local terminal = window and MyArch.terminal_classes[window.class]
    local mods = terminal and terminal_shift and "CTRL + SHIFT" or "CTRL"
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
        hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
end
MyArch.universal_key = universal_key
bind("SUPER + C", function() universal_key("c", true) end, "Copiar")
bind("SUPER + V", function() universal_key("v", true) end, "Colar")
bind("SUPER + X", function() universal_key("x", false) end, "Recortar")
bind("SUPER + A", function() universal_key("a", false) end, "Selecionar tudo")
bind("SUPER + CTRL + V", hl.dsp.exec_cmd(ipc .. "panel toggle clipboard"), "Abrir histórico da área de transferência")
