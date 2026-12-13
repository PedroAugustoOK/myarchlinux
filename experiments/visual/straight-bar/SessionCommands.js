.pragma library

// Fixed argument lists; a menu label or IPC string is never interpreted as a command.
function command(action) {
    switch (action) {
    case "logout": return ["/usr/bin/hyprctl", "dispatch", "hl.dsp.exit()"]
    case "reboot": return ["/usr/bin/systemctl", "reboot"]
    case "poweroff": return ["/usr/bin/systemctl", "poweroff"]
    default: return []
    }
}
