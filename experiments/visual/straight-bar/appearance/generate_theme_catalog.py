#!/usr/bin/env python3
"""Validate the declarative built-in theme catalog and generate QML data."""
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
COLORS = ("bar", "barText", "barAccent", "desktop", "frame", "border", "foreground",
          "muted", "accent", "tile", "raised", "selected", "divider", "success", "warning", "error")
ICONS = {"Colloid", "MyArch-Colloid-Purple-Catppuccin", "MyArch-Colloid-Purple-Dracula",
         "MyArch-Colloid-Teal-Everforest", "MyArch-Colloid-Yellow-Nord", "MyArch-Colloid-Pink-Catppuccin"}


def render(source):
    data = json.loads(source)
    if not isinstance(data, dict) or data.get("version") != 1 or not isinstance(data.get("themes"), list):
        raise ValueError("Invalid theme catalog")
    seen = set()
    for entry in data["themes"]:
        if not isinstance(entry, dict):
            raise ValueError("Invalid theme entry")
        identity, name, artwork, palette = (entry.get(k) for k in ("id", "name", "artwork", "colors"))
        if (not isinstance(identity, str) or not re.fullmatch(r"[a-z0-9-]+", identity) or identity in seen
                or not isinstance(name, str) or not name or not isinstance(artwork, int)
                or isinstance(artwork, bool) or not 1 <= artwork <= 6 or not isinstance(palette, dict)
                or palette.get("iconTheme") not in ICONS):
            raise ValueError("Invalid theme metadata")
        if any(not isinstance(palette.get(k), str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", palette[k]) for k in COLORS):
            raise ValueError("Invalid theme color")
        ansi = palette.get("ansi")
        if not isinstance(ansi, list) or len(ansi) != 16 or any(
                not isinstance(color, str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", color) for color in ansi):
            raise ValueError("Invalid terminal palette")
        seen.add(identity)
    expected = {f"{family}-{mode}" for family in ("lula", "oraculo", "veredas")
                for mode in ("light", "dark")}
    if seen != expected or any(entry["colors"].get("mode") != entry["id"].rsplit("-", 1)[1]
                               for entry in data["themes"]):
        raise ValueError("Incomplete or inconsistent paired theme catalog")
    return (".pragma library\n// Generated from themes.json by generate_theme_catalog.py; do not edit.\n"
            "var data = " + json.dumps(data, ensure_ascii=True, indent=2) + ";\n")


def main():
    output = render((HERE / "themes.json").read_text(encoding="utf-8"))
    dest = HERE / "ThemeCatalog.js"
    if sys.argv[1:] == ["--check"]:
        if not dest.is_file() or dest.read_text(encoding="utf-8") != output:
            raise SystemExit("Generated theme catalog is out of date")
    elif sys.argv[1:]:
        raise SystemExit("Expected --check or no arguments")
    else:
        dest.write_text(output, encoding="utf-8")


if __name__ == "__main__":
    main()
