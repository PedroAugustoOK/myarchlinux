#!/usr/bin/env python3
"""Review theme candidates with MyArch's resolver and synthetic preview."""

import argparse
import json
from pathlib import Path
import shutil
from string import Template
import subprocess
import sys
import tempfile


SHELL = Path(__file__).resolve().parents[4] / "experiments/visual/straight-bar"
sys.path.insert(0, str(SHELL))

from theme_catalog import discover


def luminance(color):
    rgb = [int(color[index:index + 2], 16) / 255 for index in (1, 3, 5)]
    linear = [value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4 for value in rgb]
    return sum(value * weight for value, weight in zip(linear, (0.2126, 0.7152, 0.0722)))


def review_contrast(palette):
    for ink, surface, threshold in (
        ("barText", "bar", 4.5),
        ("barAccent", "bar", 4.5),
        ("barAccent", "selected", 4.5),
        ("foreground", "frame", 4.5),
        ("foreground", "tile", 4.5),
        ("foreground", "selected", 4.5),
        ("muted", "frame", 4.5),
        ("muted", "tile", 4.5),
        ("frame", "accent", 4.5),
        ("accent", "tile", 3),
        ("accent", "selected", 3),
        ("warning", "frame", 4.5),
        ("error", "frame", 4.5),
        ("success", "frame", 4.5),
    ):
        yield f"{ink} on {surface}", palette[ink], palette[surface], threshold

    foot = palette.get("footOverrides", {})
    background = foot.get("background", palette["frame"])
    yield "Foot text", foot.get("foreground", palette["foreground"]), background, 4.5
    yield "Foot selection", foot.get("selection-foreground", background), foot.get(
        "selection-background", palette["accent"]), 4.5
    for index, color in enumerate(palette["ansi"]):
        group = "regular" if index < 8 else "bright"
        yield f"Foot ANSI {index}", foot.get(f"{group}{index % 8}", color), background, 4.5


def check_pair(entries):
    if len(entries) != 2:
        return False
    stem, _, _ = entries[0]["id"].rpartition("-")
    return bool(stem) and {entry["id"] for entry in entries} == {f"{stem}-light", f"{stem}-dark"} and all(
        entry["id"].endswith("-" + entry["colors"]["mode"]) for entry in entries
    )


def capture(entries, output):
    runner = shutil.which("qmltestrunner6") or shutil.which("qmltestrunner")
    if runner is None:
        runner = Path("/usr/lib/qt6/bin/qmltestrunner")
    if not Path(runner).is_file():
        raise ValueError("Qt 6 qmltestrunner is required for captures")
    if output.exists() and (not output.is_dir() or any(output.iterdir())):
        raise ValueError("Capture output must be an empty directory")
    output.parent.mkdir(parents=True, exist_ok=True)

    with (tempfile.TemporaryDirectory(prefix="myarch-theme-review-") as directory,
          tempfile.TemporaryDirectory(prefix=".myarch-captures-", dir=output.parent) as staging):
        private = Path(directory)
        runtime = private / "runtime"
        runtime.mkdir(mode=0o700)
        bus = f"unix:path={runtime / 'no-bus'}"
        environment = {
            "PATH": "/usr/bin:/bin",
            "LANG": "C.UTF-8",
            "HOME": str(private),
            "XDG_CONFIG_HOME": str(private / "config"),
            "XDG_DATA_HOME": str(private / "data"),
            "XDG_CACHE_HOME": str(private / "cache"),
            "XDG_RUNTIME_DIR": str(runtime),
            "DBUS_SESSION_BUS_ADDRESS": bus,
            "DBUS_SYSTEM_BUS_ADDRESS": bus,
            "QT_QPA_PLATFORM": "offscreen",
            "QT_QUICK_BACKEND": "software",
            "QT_SCALE_FACTOR": "1",
        }
        template = Path(__file__).with_name("tst_theme.qml.in").read_text(encoding="utf-8")
        test = private / "tst_theme.qml"
        test.write_text(Template(template).substitute(
            appearance=json.dumps((SHELL / "appearance").as_uri()),
            preview=json.dumps((SHELL / "main.qml").as_uri()),
            entries=json.dumps([{"id": entry["id"], "colors": entry["colors"]} for entry in entries]),
            output=json.dumps(staging),
        ), encoding="utf-8")
        result = subprocess.run([str(runner), "-input", str(test)], cwd=private, env=environment,
                                capture_output=True, text=True, timeout=30 + 8 * len(entries))
        if result.returncode:
            raise ValueError("Qt capture failed:\n" + result.stdout + result.stderr)
        Path(staging).replace(output)
    print(f"Captures written to {output}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("variants", type=Path, help="directory containing theme variant directories")
    parser.add_argument("--pair", action="store_true", help="require a matching light and dark variant")
    parser.add_argument("--captures", type=Path, help="render fixture previews to a new or empty directory")
    options = parser.parse_args()
    root = options.variants.resolve()
    try:
        variant_dirs = {path.name for path in root.iterdir() if not path.name.startswith(".")
                        and (path.is_dir() or path.is_symlink())}
        catalog = discover([root])
        entries = catalog["themes"]
        ignored = variant_dirs - {entry["id"] for entry in entries} - set(catalog["invalid"])
        problems = sorted(set(catalog["invalid"]) | ignored)
        if problems:
            raise ValueError("Invalid or unsupported variant directories: " + ", ".join(problems))
        if not entries:
            raise ValueError("No variants found. Pass the parent of the theme directories.")
        if options.pair and not check_pair(entries):
            raise ValueError("Expected one <family>-light and one <family>-dark, with matching resolved modes")

        for entry in entries:
            palette = entry["colors"]
            print(f"{entry['id']} ({palette['mode']})")
            for finding in entry["compatibility"]:
                print(f"  Compatibility: {finding}")
            for label, ink, surface, minimum in review_contrast(palette):
                first, second = sorted((luminance(ink), luminance(surface)))
                ratio = (second + 0.05) / (first + 0.05)
                if ratio < minimum:
                    print(f"  Review contrast: {label} {ratio:.2f}:1 (target {minimum:g}:1)")
        if options.captures:
            capture(entries, options.captures.resolve())
    except (OSError, ValueError, subprocess.TimeoutExpired) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
