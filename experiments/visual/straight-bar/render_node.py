"""Select one DRM render device for an isolated Wayland run."""
import os
from pathlib import Path
import re


def usable(node, directory):
    return (node.parent == directory and re.fullmatch(r"renderD[0-9]+", node.name)
            and not node.is_symlink() and node.is_char_device()
            and os.access(node, os.R_OK | os.W_OK))


def select(requested=None, directory=Path("/dev/dri")):
    if requested is not None:
        node = requested.resolve()
        if not usable(node, directory):
            raise ValueError("Expected an accessible /dev/dri/renderD* character device")
        return node
    candidates = [node for node in directory.glob("renderD*") if usable(node, directory)]
    if not candidates:
        raise ValueError("No accessible DRM render node found")
    if len(candidates) > 1:
        raise ValueError("Multiple DRM render nodes available. Select one with --render-node")
    return candidates[0]


def parse_options(parser):
    parser.add_argument("--render-node", type=Path, help="DRM device (required for multiple accessible GPUs)")
    options = parser.parse_args()
    try:
        options.render_node = select(options.render_node)
    except (OSError, ValueError, RuntimeError) as error:
        parser.error(str(error))
    return options
