"""Exercise package planning and handoff without mutating the host."""

import importlib.util
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/package_installer.py"
SPEC = importlib.util.spec_from_file_location("package_installer", SCRIPT)
installer = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(installer)


class PackageInstallerTest(unittest.TestCase):
    def test_local_catalog_preserves_repository_identity_and_installed_version(self):
        search = ("first/widget 1-1 [installed]\n    Widget utility\n"
                  "second/widget 2-1 [installed: 1-1]\n    Alternative\n")
        with patch.object(installer, "pacman", side_effect=[("widget 1-1\n", ""), (search, "")]):
            entries = installer.official_catalog()
        self.assertEqual([(row["repository"], row["installed"], row["summary"]) for row in entries],
                         [("first", "1-1", "Widget utility"), ("second", "1-1", "Alternative")])

    def test_binary_plan_resolves_implicit_dependencies_and_rejects_group(self):
        fields = "Repository : extra\nName : widget\n"
        result = "core runtime 3-2 0\nextra widget 2-1 123\n"
        with patch.object(installer, "pacman", side_effect=[(fields, ""), (result, "")]) as pacman:
            plan = installer.installation_plan("official", ["extra/widget"])
        self.assertEqual([(row["name"], row["download"]) for row in plan["rows"]],
                         [("runtime", 0), ("widget", 123)])
        args = pacman.call_args.args
        self.assertEqual(args[0], "-Sp")
        self.assertEqual(args[-2:], ("--", "extra/widget"))
        with (patch.object(installer, "pacman", return_value=(fields, "")),
              self.assertRaises(installer.RequestError)):
            installer.installation_plan("official", ["extra/widgets"])

    def test_conflicts_use_installed_qualified_relations(self):
        with patch.object(installer, "pacman", return_value=("lib-other>3\n", "")) as pacman:
            matches = installer.installed_conflicts("widget", ["widget", "widget-legacy", "lib-other>3"])
        self.assertEqual(matches, ["widget-legacy"])
        self.assertEqual(pacman.call_args.args, ("-T", "--", "widget-legacy", "lib-other>3"))

    def test_aur_selection_is_exact_and_invalid_targets_never_launch(self):
        for source, target in (("aur", "extra/widget"), ("official", "aur/widget"),
                               ("official", "extra/--noconfirm"), ("aur", "aur/../widget")):
            with self.subTest(source=source, target=target), patch.object(installer.subprocess, "Popen") as popen:
                with self.assertRaises(installer.RequestError):
                    installer.launch(source, "a" * 64, [target])
                popen.assert_not_called()
        rows = {"widget-git": {"Version": "1-1", "LastModified": 11}}
        with patch.object(installer, "aur_info", return_value=rows):
            first = installer.installation_plan("aur", ["aur/widget-git"])
            rows["widget-git"]["LastModified"] += 1
            second = installer.installation_plan("aur", ["aur/widget-git"])
            self.assertNotEqual(first["review"], second["review"])
            with self.assertRaises(installer.RequestError):
                installer.installation_plan("aur", ["aur/unlisted"])

    def test_terminal_rechecks_review_and_uses_an_interactive_command_for_each_source(self):
        for source, target, first in (("official", "extra/widget", installer.SUDO),
                                      ("aur", "aur/widget", installer.YAY)):
            with (self.subTest(source=source), tempfile.TemporaryDirectory() as runtime,
                  patch.dict(installer.os.environ, XDG_RUNTIME_DIR=runtime),
                  patch.object(installer.os, "geteuid", return_value=1000),
                  patch.object(installer.sys.stdin, "isatty", return_value=True),
                  patch.object(installer, "installation_plan", return_value={"review": "new", "canLaunch": True}),
                  patch.object(installer, "installed_versions", return_value={"widget": "2-1"}),
                  patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)) as run,
                  patch("builtins.print")):
                with self.assertRaises(installer.RequestError):
                    installer.install_interactively(source, "old", [target])
                run.assert_not_called()
                installer.install_interactively(source, "new", [target])
                command = run.call_args.args[0]
                self.assertEqual(command[0], first)
                self.assertEqual(command[-2:], ["--", target])
                self.assertNotIn("--noconfirm", command)
                self.assertNotIn("-Sy", command)
                self.assertNotIn("-y", command)
                if source == "aur":
                    self.assertIn("--diffmenu", command)
