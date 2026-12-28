#!/usr/bin/env python3
"""Build folder-only overlays inheriting the locally installed Colloid theme.

The generated SVGs are derived from the user's installed Colloid artwork;
each overlay includes its GPL license and a modification/provenance notice.
"""
import ctypes
import errno
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import tempfile

COLOR = re.compile(r"#[0-9a-fA-F]{6}\Z")
HIGHLIGHT = re.compile(rb"(\.ColorScheme-Highlight\s*\{\s*color:\s*)#60c0f0", re.I)
OUTLINE = re.compile(rb"(\.ColorScheme-Text\s*\{\s*color:\s*)#363636\b", re.I)
FOLDER_THEME = re.compile(r"Colloid|MyArch-Colloid-Folders-[0-9a-f]{6}-[0-9a-f]{12}")
LINK = re.compile(rb"(?:xlink:href|href)\s*=\s*[\"']([^\"']+)", re.I)
CSS_URL = re.compile(rb"url\(\s*[\"']?([^\s)\"']+)", re.I)
PREFIXES = ("folder", "default-folder", "inode-directory", "user-home", "user-desktop",
            "user-images", "user-pictures")
SIZES = ("16", "22", "24", "scalable")


def _icon_data(path, allowed_root):
    resolved = path.resolve(strict=True)
    if not resolved.is_relative_to(allowed_root) or not resolved.is_file() or resolved.stat().st_size > 262144:
        raise ValueError("Colloid folder artwork is unavailable or outside the icon directory")
    data = resolved.read_bytes()
    if (b"<svg" not in data[:4096] or re.search(rb"<script\b|<!ENTITY|\son[a-z]+\s*=", data, re.I)
            or any(not link.startswith((b"#", b"data:")) for link in LINK.findall(data))
            or any(not link.startswith((b"#", b"data:")) for link in CSS_URL.findall(data))):
        raise ValueError("Invalid Colloid folder artwork")
    return data


def _index(name, inherited="Colloid", comment="Colloid folders in the MyArch accent"):
    directories = [f"places/{size}" for size in SIZES]
    scaled = [f"places@2x/{size}" for size in SIZES]
    lines = ["[Icon Theme]", f"Name={name}", f"Comment={comment}",
             f"Inherits={inherited}", "Example=folder", "Directories=" + ",".join(directories),
             "ScaledDirectories=" + ",".join(scaled), ""]
    for scale in (1, 2):
        for size in SIZES:
            path = f"places{'@2x' if scale == 2 else ''}/{size}"
            lines.extend([f"[{path}]", f"Size={64 if size == 'scalable' else size}"])
            if scale == 2:
                lines.append("Scale=2")
            lines.append("Context=Places")
            if size == "scalable":
                lines.extend(["MinSize=32", "MaxSize=512", "Type=Scalable"])
            else:
                lines.append("Type=Fixed")
            lines.append("")
    return "\n".join(lines).encode()


def _matches(directory, files):
    if directory.is_symlink() or not directory.is_dir():
        return False
    expected_dirs = {"places", *(f"places/{size}" for size in SIZES)}
    expected_files = set(files)
    found_dirs, found_files = set(), set()
    for parent, dirs, names in os.walk(directory, followlinks=False):
        parent = Path(parent)
        for name in dirs:
            path = parent / name
            relative = path.relative_to(directory).as_posix()
            if path.is_symlink():
                if relative != "places@2x" or os.readlink(path) != "places":
                    return False
                found_files.add(relative)
            else:
                found_dirs.add(relative)
        for name in names:
            path = parent / name
            relative = path.relative_to(directory).as_posix()
            if (path.is_symlink() or relative not in files or not path.is_file()
                    or path.stat().st_size != len(files[relative]) or path.read_bytes() != files[relative]):
                return False
            found_files.add(relative)
    return found_dirs == expected_dirs and found_files == expected_files | {"places@2x"}


def _read_license(base):
    allowed = base.resolve(strict=True).parent
    license_file = (base / "LICENSE").resolve(strict=True)
    if not license_file.is_relative_to(allowed) or license_file.stat().st_size > 262144:
        raise ValueError("Colloid license is unavailable")
    license_data = license_file.read_bytes()
    if b"GNU GENERAL PUBLIC LICENSE" not in license_data or b"Version 3" not in license_data:
        raise ValueError("Colloid GPLv3 license not found")
    return allowed, license_data


def ensure(base, icons_root, accent):
    """Return a validated overlay name, without changing any existing theme."""
    if not isinstance(accent, str) or not COLOR.fullmatch(accent):
        raise ValueError("Invalid folder accent")
    accent = accent.lower()
    base, icons_root = Path(base), Path(icons_root)
    allowed, license_data = _read_license(base)

    selected = {}
    scalable = base / "places/scalable"
    for path in sorted(scalable.iterdir(), key=lambda item: item.name):
        if path.suffix != ".svg" or not path.name.startswith(PREFIXES) or not path.is_file():
            continue
        data = _icon_data(path, allowed)
        if HIGHLIGHT.search(data):
            selected[path.name] = data
    if "folder.svg" not in selected:
        raise ValueError("Unsupported Colloid folder artwork")

    files = {}
    for name, data in selected.items():
        files[f"places/scalable/{name}"] = HIGHLIGHT.sub(lambda match: match.group(1) + accent.encode(), data)
        for size in SIZES[:-1]:
            path = base / "places" / size / name
            if path.is_file():
                original = _icon_data(path, allowed)
                files[f"places/{size}/{name}"] = HIGHLIGHT.sub(
                    lambda match: match.group(1) + accent.encode(), original)
    fingerprint = hashlib.sha256(b"myarch-colloid-folder-overlay-v1\0" + accent.encode() + license_data)
    for name, data in sorted(files.items()):
        fingerprint.update(name.encode() + b"\0" + hashlib.sha256(data).digest())
    digest = fingerprint.hexdigest()
    name = f"MyArch-Colloid-Folders-{accent[1:]}-{digest[:12]}"
    files["index.theme"] = _index(name)
    files["LICENSE"] = license_data
    files["MYARCH-NOTICE.txt"] = (
        "Folder-only overlay derived from the locally installed Colloid icon theme.\n"
        "Source: https://github.com/vinceliuice/Colloid-icon-theme; installed revision unknown.\n"
        f"MyArch modification: replace the Colloid folder highlight with {accent}.\n"
        "Other icons are inherited from the original Colloid theme.\n"
        f"Source and generated folder content fingerprint: {digest}\n"
        "The accompanying GPLv3 license applies to the derived artwork.\n"
    ).encode()
    return _publish(icons_root, name, files)


def ensure_chooser(base, icons_root, foreground, inherited):
    """Retint Colloid's small outlined folders for the file chooser stylesheet."""
    if not COLOR.fullmatch(foreground) or not FOLDER_THEME.fullmatch(inherited):
        raise ValueError("Invalid file chooser icon theme parameters")
    foreground = foreground.lower()
    base, icons_root = Path(base), Path(icons_root)
    allowed, license_data = _read_license(base)
    files = {}
    for size in SIZES[:-1]:
        directory = base / "places" / size
        if not directory.is_dir():
            continue
        for path in sorted(directory.glob("*.svg")):
            if path.stem.endswith("-symbolic") or not path.name.startswith(PREFIXES) or not path.is_file():
                continue
            original = _icon_data(path, allowed)
            changed = OUTLINE.sub(lambda match: match.group(1) + foreground.encode(), original)
            if changed != original:
                files[f"places/{size}/{path.name}"] = changed
    if not any(f"places/{size}/folder.svg" in files for size in SIZES[:-1]):
        raise ValueError("Unsupported Colloid folder outlines")

    fingerprint = hashlib.sha256(b"myarch-colloid-chooser-overlay-v1\0" + inherited.encode() + license_data)
    for path, content in sorted(files.items()):
        fingerprint.update(path.encode() + b"\0" + hashlib.sha256(content).digest())
    digest = fingerprint.hexdigest()
    name = f"MyArch-Colloid-Chooser-{foreground[1:]}-{digest[:12]}"
    files["index.theme"] = _index(name, inherited, "Colloid folder outlines for GTK file dialogs")
    files["LICENSE"] = license_data
    files["MYARCH-NOTICE.txt"] = (
        "Folder-only overlay derived from the locally installed Colloid icon theme.\n"
        "Source: https://github.com/vinceliuice/Colloid-icon-theme; installed revision unknown.\n"
        f"MyArch modification: recolor small monochrome folder outlines to {foreground}.\n"
        f"Other icons inherit from {inherited}, which uses Colloid artwork.\n"
        f"Generated folder content fingerprint: {digest}\n"
        "The accompanying GPLv3 license applies to the derived artwork.\n"
    ).encode()
    return _publish(icons_root, name, files)


def _publish(icons_root, name, files):
    icons_root.mkdir(parents=True, exist_ok=True)
    destination = icons_root / name
    if destination.exists() or destination.is_symlink():
        if not _matches(destination, files):
            raise ValueError("Existing folder icon variant differs; it was not replaced")
        return name

    stage = Path(tempfile.mkdtemp(prefix=".myarch-folders-", dir=icons_root))
    try:
        for size in SIZES:
            (stage / "places" / size).mkdir(parents=True)
        (stage / "places@2x").symlink_to("places", target_is_directory=True)
        for relative, content in files.items():
            (stage / relative).write_bytes(content)
        rename = ctypes.CDLL(None, use_errno=True).renameat2
        rename.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_uint]
        rename.restype = ctypes.c_int
        if rename(-100, os.fsencode(stage), -100, os.fsencode(destination), 1):
            error = ctypes.get_errno()
            if error != errno.EEXIST or not _matches(destination, files):
                raise OSError(error, "Cannot safely publish folder icon variant")
        if not _matches(destination, files):
            raise ValueError("Published folder icon variant did not verify")
    finally:
        if stage.exists():
            shutil.rmtree(stage)
    return name
