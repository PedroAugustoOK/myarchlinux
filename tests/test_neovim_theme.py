"""Exercise the Neovim palette and atomic theme updates in a private profile."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


CONFIG = Path(__file__).resolve().parents[1] / "config/nvim"


@unittest.skipUnless(shutil.which("nvim"), "Neovim is not installed")
class NeovimThemeTest(unittest.TestCase):
    def test_fallback_and_live_atomic_update(self):
        with tempfile.TemporaryDirectory(prefix="myarch-nvim-theme-") as temporary:
            root = Path(temporary)
            directory = root / "config/myarchlinux"
            directory.mkdir(parents=True)
            palette = directory / "terminal-colors.json"
            palette.write_text("invalid JSON")
            replacement = directory / "replacement.json"
            replacement.write_text(json.dumps({
                "foreground": "#c4e4e4", "frame": "#0f2528",
                "accent": "#5addd1", "border": "#436e70",
            }))
            script = root / "test.lua"
            script.write_text('''
vim.opt.runtimepath:prepend(vim.env.MYARCH_NVIM_CONFIG)
vim.cmd.colorscheme("myarch")
local function background()
  return vim.api.nvim_get_hl(0, { name = "Normal" }).bg
end
assert(background() == tonumber("1d1b25", 16), "invalid palette must use fallback")
require("myarch.theme").watch()
vim.uv.fs_rename(vim.env.MYARCH_REPLACEMENT, vim.env.MYARCH_PALETTE)
assert(vim.wait(3000, function() return background() == tonumber("0f2528", 16) end, 20),
  "atomic palette replacement must recolor the running editor")
local full = vim.env.MYARCH_PALETTE:gsub("terminal%-colors.json$", "theme-colors.json")
local data = { version = 1, colors = { foreground = "#e1f1e9", frame = "#1a2f28",
  accent = "#89d7b5", border = "#456d5d", raised = "#2c4a3e", selected = "#305648", muted = "#adcbbb" },
  ansi = { "#1a2f28", "#f38ba8", "#a6e3a1", "#f9e2af", "#89b4fa", "#89d7b5", "#94e2d5", "#e1f1e9",
           "#adcbbb", "#ffacc4", "#c2f2bd", "#fff0c7", "#adcaff", "#89d7b5", "#b4f2e9", "#e1f1e9" } }
local f = assert(io.open(full .. ".tmp", "w")); f:write(vim.json.encode(data)); f:close()
assert(vim.uv.fs_rename(full .. ".tmp", full))
assert(vim.wait(3000, function() return background() == tonumber("1a2f28", 16) end, 20),
  "extended palette must recolor the running editor")
assert(vim.api.nvim_get_hl(0, { name = "String" }).fg == tonumber("a6e3a1", 16), "syntax should use ANSI palette")
vim.cmd.colorscheme("habamax")
vim.uv.fs_unlink(vim.env.MYARCH_PALETTE)
vim.wait(100)
assert(vim.g.colors_name == "habamax", "respect a user-selected colorscheme")
''')
            env = os.environ.copy()
            env.update(HOME=str(root), XDG_CONFIG_HOME=str(root / "config"),
                       XDG_DATA_HOME=str(root / "data"), XDG_STATE_HOME=str(root / "state"),
                       XDG_CACHE_HOME=str(root / "cache"), MYARCH_NVIM_CONFIG=str(CONFIG),
                       MYARCH_REPLACEMENT=str(replacement), MYARCH_PALETTE=str(palette))
            result = subprocess.run(["nvim", "--headless", "-u", "NONE", "-l", str(script)],
                                    env=env, capture_output=True, text=True, timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
