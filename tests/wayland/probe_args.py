"""Use the nested pilot's DRM selection in standalone Wayland probes."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "experiments/visual/straight-bar"))
from render_node import parse_options
sys.path.pop(0)

__all__ = ["parse_options"]
