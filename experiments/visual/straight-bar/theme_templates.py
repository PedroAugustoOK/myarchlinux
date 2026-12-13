#!/usr/bin/env python3
"""Render bounded theme color templates as data, never as executable code."""
import re

TOKEN = re.compile(r"{{\s*(.*?)\s*}}")
NAME = re.compile(r"[A-Za-z_][A-Za-z0-9_]*\Z")
HEX = re.compile(r"#[0-9a-fA-F]{6}\Z")
GRADIENT_STOP = re.compile(r"(?:rgba\([0-9a-fA-F]{8}\)|rgb\([0-9a-fA-F]{6}\)|#[0-9a-fA-F]{6})\Z")


def render(text, values):
    if not isinstance(text, str) or len(text) > 262144:
        raise ValueError("Invalid theme template")

    def lookup(name):
        if not NAME.fullmatch(name) or name not in values:
            raise ValueError("Unknown template color")
        value = values[name]
        if not isinstance(value, str) or not HEX.fullmatch(value):
            raise ValueError("Invalid template color")
        return value.lower()

    def format_color(value, suffix):
        if suffix == "strip": return value[1:]
        if suffix == "rgb": return ",".join(str(int(value[i:i + 2], 16)) for i in (1, 3, 5))
        return value

    def gradient(name, fallback):
        value = values.get(name, values.get(fallback, ""))
        if not isinstance(value, str):
            raise ValueError("Invalid gradient")
        parts = value.split()
        angle = "0"
        if parts and re.fullmatch(r"-?\d{1,3}(?:\.\d+)?deg", parts[-1]):
            angle = parts.pop()[:-3]
        if not parts or len(parts) > 10 or not all(GRADIENT_STOP.fullmatch(part) for part in parts):
            raise ValueError("Invalid gradient")
        return parts, angle

    def replace(match):
        parts = match.group(1).split()
        if len(parts) == 1:
            token = parts[0]
            suffix = ""
            for ending in ("_strip", "_rgb"):
                if token.endswith(ending):
                    token, suffix = token[:-len(ending)], ending[1:]
                    break
            return format_color(lookup(token), suffix)
        if len(parts) == 4 and parts[0] in ("mix", "mix_strip", "mix_rgb"):
            a, b = lookup(parts[1]), lookup(parts[2])
            amount = parts[3]
            try:
                ratio = float(amount[:-1]) / 100 if amount.endswith("%") else float(amount)
                if not amount.endswith("%") and 1 < ratio <= 100:
                    ratio /= 100
            except ValueError as error:
                raise ValueError("Invalid mix amount") from error
            if not 0 <= ratio <= 1:
                raise ValueError("Invalid mix amount")
            value = "#" + "".join(f"{round(int(a[i:i+2], 16) * (1-ratio) + int(b[i:i+2], 16) * ratio):02x}" for i in (1, 3, 5))
            suffix = parts[0].removeprefix("mix").lstrip("_")
            return format_color(value, suffix)
        if len(parts) == 3 and parts[0] in ("hypr_gradient", "shell_gradient", "gradient_start"):
            if not NAME.fullmatch(parts[1]) or not NAME.fullmatch(parts[2]):
                raise ValueError("Invalid gradient name")
            stops, angle = gradient(parts[1], parts[2])
            if parts[0] == "shell_gradient":
                return " ".join(stops) + (" " + angle + "deg" if len(stops) > 1 else "")
            if parts[0] == "gradient_start":
                first = stops[0]
                return first if first.startswith("#") else "#" + first[first.index("(")+1:first.index("(")+7].lower()
            quoted = ", ".join('"' + stop + '"' for stop in stops)
            return "{ colors = { " + quoted + " }, angle = " + angle + " }"
        raise ValueError("Unsupported template expression")

    result = TOKEN.sub(replace, text)
    if "{{" in result or "}}" in result:
        raise ValueError("Invalid template expression")
    return result
