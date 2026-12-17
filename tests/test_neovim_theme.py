"""Exercise the Neovim palette and atomic theme updates in a private profile."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import tomllib
import unittest


CONFIG = Path(__file__).resolve().parents[1] / "config/nvim"
SHELL = CONFIG.parents[1] / "experiments/visual/straight-bar"


@unittest.skipUnless(shutil.which("nvim"), "Neovim is not installed")
class NeovimThemeTest(unittest.TestCase):
    @unittest.skipUnless(os.access("/usr/lib/qt6/bin/qmlls", os.X_OK), "Qt QML server is unavailable")
    def test_minimal_profile_opens_qml_without_plugins(self):
        with tempfile.TemporaryDirectory(prefix="myarch-nvim-minimal-") as directory:
            root = Path(directory)
            config = root / "config/nvim"
            for name in ("colors/myarch.lua", "lua/myarch/theme.lua"):
                (config / name).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(CONFIG / name, config / name)
            shutil.copyfile(CONFIG / "minimal.lua", config / "init.lua")
            sample = root / "Panel.qml"
            sample.write_text("import QtQuick\nItem {}\n")
            (root / ".git").mkdir()
            check = """
            local ready = vim.wait(7000, function()
              local client = vim.lsp.get_clients({ name = "qmlls", bufnr = 0 })[1]
              return client and client.initialized
            end)
            if not ready or vim.g.colors_name ~= "myarch" or vim.bo.filetype ~= "qml" then
              vim.cmd("cquit 1")
            end
            """
            env = {"PATH": "/usr/bin:/bin", "HOME": directory, "XDG_CONFIG_HOME": str(root / "config")}
            result = subprocess.run(["nvim", "-i", "NONE", "--headless", str(sample),
                                     "+lua " + check, "+qa"], env=env, cwd=root,
                                    text=True, capture_output=True, timeout=15)
            self.assertEqual(result.returncode, 0, result.stderr)

    def test_paired_themes_live_modes_and_text_contrast(self):
        sys.path.insert(0, str(SHELL))
        try:
            from theme_catalog import translate
        finally:
            sys.path.pop(0)
        cases = []
        for family in ("lula", "oraculo", "veredas"):
            for mode in ("light", "dark"):
                identity = f"{family}-{mode}"
                with (SHELL / "appearance/themes" / identity / "colors.toml").open("rb") as file:
                    colors = translate(tomllib.load(file))
                cases.append({"id": identity, "mode": mode, "colors": colors})

        with tempfile.TemporaryDirectory(prefix="myarch-nvim-contrast-") as temporary:
            root = Path(temporary)
            directory = root / "config/myarchlinux"
            directory.mkdir(parents=True)
            (root / "cases.json").write_text(json.dumps(cases))
            script = root / "test.lua"
            script.write_text('''
vim.opt.runtimepath:prepend(vim.env.MYARCH_NVIM_CONFIG)
local cases = vim.json.decode(table.concat(vim.fn.readfile(vim.env.MYARCH_CASES), "\\n"))
local path = vim.env.XDG_CONFIG_HOME .. "/myarchlinux/theme-colors.json"
local function publish(case)
  local content = vim.json.encode({ version = 1, colors = case.colors, ansi = case.colors.ansi })
  vim.fn.writefile({ content }, path .. ".tmp")
  assert(vim.uv.fs_rename(path .. ".tmp", path))
end
publish(cases[1])
vim.cmd.colorscheme("myarch")
require("myarch.theme").watch()
local result = {}
for _, case in ipairs(cases) do
  publish(case)
  local expected = tonumber(case.colors.frame:sub(2), 16)
  assert(vim.wait(3000, function()
    return vim.api.nvim_get_hl(0, { name = "Normal" }).bg == expected and vim.o.background == case.mode
  end, 20), "palette or mode did not update: " .. case.id)
  local groups = {}
  for _, name in ipairs({ "Normal", "Comment", "String", "Function", "Constant", "Type",
      "Statement", "Special", "LineNr", "CursorLineNr", "ErrorMsg", "WarningMsg",
      "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo", "DiagnosticHint", "Search", "PmenuSel" }) do
    groups[name] = vim.api.nvim_get_hl(0, { name = name, link = false })
  end
  table.insert(result, { id = case.id, mode = vim.o.background, groups = groups })
end
vim.fn.writefile({ vim.json.encode(result) }, vim.env.MYARCH_RESULTS)
''')
            env = os.environ.copy()
            env.update(HOME=str(root), XDG_CONFIG_HOME=str(root / "config"),
                       XDG_DATA_HOME=str(root / "data"), XDG_STATE_HOME=str(root / "state"),
                       XDG_CACHE_HOME=str(root / "cache"), MYARCH_NVIM_CONFIG=str(CONFIG),
                       MYARCH_CASES=str(root / "cases.json"), MYARCH_RESULTS=str(root / "result.json"))
            result = subprocess.run(["nvim", "--headless", "-u", "NONE", "-l", str(script)],
                                    env=env, capture_output=True, text=True, timeout=15)
            self.assertEqual(result.returncode, 0, result.stderr)
            actual = json.loads((root / "result.json").read_text())

        def luminance(color):
            values = [((color >> shift) & 255) / 255 for shift in (16, 8, 0)]
            linear = [v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in values]
            return sum(v * w for v, w in zip(linear, (.2126, .7152, .0722)))

        def contrast(first, second):
            high, low = sorted((luminance(first), luminance(second)), reverse=True)
            return (high + .05) / (low + .05)

        self.assertEqual(len(actual), len(cases))
        for case, found in zip(cases, actual):
            self.assertEqual((found["id"], found["mode"]), (case["id"], case["mode"]))
            colors, groups = case["colors"], found["groups"]
            backgrounds = [int(colors[key][1:], 16) for key in ("frame", "raised", "selected")]
            for name, values in groups.items():
                with self.subTest(theme=case["id"], group=name):
                    if name in ("Search", "PmenuSel", "Normal"):
                        self.assertGreaterEqual(contrast(values["fg"], values["bg"]), 4.49)
                    else:
                        for background in backgrounds:
                            self.assertGreaterEqual(contrast(values["fg"], background), 4.49)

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
