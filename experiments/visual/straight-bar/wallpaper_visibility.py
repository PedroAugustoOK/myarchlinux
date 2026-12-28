"""Find outputs covered by a true fullscreen window without changing Hyprland."""
import json
import subprocess


def covered_outputs(monitors, clients):
    if not isinstance(monitors, list) or not isinstance(clients, list):
        raise ValueError("Invalid compositor state")  # noqa: TRY004 - Treat malformed payloads as JSON validation errors.
    output = {}
    active = {}
    for monitor in monitors:
        if not isinstance(monitor, dict):
            continue
        name, identifier = monitor.get("name"), monitor.get("id")
        workspace = monitor.get("activeWorkspace") or {}
        special = monitor.get("specialWorkspace") or {}
        if not isinstance(name, str) or type(identifier) is not int:
            continue
        workspace_ids = {part.get("id") for part in (workspace, special)
                         if isinstance(part, dict) and type(part.get("id")) is int and part.get("id") != 0}
        output[name] = False
        active[identifier] = (name, workspace_ids)
    for client in clients:
        if not isinstance(client, dict) or client.get("mapped") is False or client.get("hidden") is True:
            continue
        identifier, mode = client.get("monitor"), client.get("fullscreen")
        workspace = client.get("workspace") or {}
        if type(identifier) is not int or type(mode) is not int or not (mode & 2):
            continue
        if identifier in active and isinstance(workspace, dict) and workspace.get("id") in active[identifier][1]:
            output[active[identifier][0]] = True
    return output


def main():
    try:
        monitors = json.loads(subprocess.check_output(["/usr/bin/hyprctl", "-j", "monitors"],
                                                      stderr=subprocess.DEVNULL, timeout=3))
        clients = json.loads(subprocess.check_output(["/usr/bin/hyprctl", "-j", "clients"],
                                                     stderr=subprocess.DEVNULL, timeout=3))
        print(json.dumps(covered_outputs(monitors, clients)))
    except (OSError, ValueError, subprocess.SubprocessError):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
