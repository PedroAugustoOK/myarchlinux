-- Adapted from Omarchy default/hypr/pop.lua at
-- a596c920856f2967d7b41daa30abcb70d8f12493 (MIT); see licenses/omarchy-MIT.txt.
-- Modifications: retain subscription handles and fit windows on the destination output.
-- Hyprland moves a floating window to another monitor at the same offset from its origin,
-- so a popped-out window (Super+O) would land off-center or off a smaller screen.

local function popped(window)
  for _, tag in ipairs(window.tags or {}) do
    if tag == "pop" then
      return true
    end
  end

  return false
end

-- A dispatcher move fires this before the window lands, while window.monitor is still
-- the one it is leaving, so the center waits a loop. A mouse drag has already landed.
MyArch.pop_recentering = hl.on("window.move_to_workspace", function(window, workspace)
  if not (window and workspace and window.monitor and workspace.monitor) then return end
  if not (popped(window) or MyArch.manages_window_geometry(window)) then return end

  local target = "address:" .. window.address
  local changed_monitor = window.monitor.id ~= workspace.monitor.id
  hl.timer(function()
    MyArch.fit_floating_window(hl.get_window(target), changed_monitor)
  end, { timeout = 1, type = "oneshot" })
end)

MyArch.fit_windows_on_layout = hl.on("monitor.layout_changed", function()
  hl.timer(function()
    for _, window in ipairs(hl.get_windows()) do
      if popped(window) or MyArch.manages_window_geometry(window) then
        MyArch.fit_floating_window(window, false)
      end
    end
  end, { timeout = 1, type = "oneshot" })
end)
