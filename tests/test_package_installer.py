"""Exercise package planning and handoff without mutating the host."""

import gzip
import importlib.util
import io
import json
import os
import pty
import select
import shutil
import subprocess
import sys
import tempfile
import unittest
from contextlib import nullcontext
from pathlib import Path
from unittest.mock import patch
from urllib.error import URLError

SCRIPT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/package_installer.py"
SPEC = importlib.util.spec_from_file_location("package_installer", SCRIPT)
installer = importlib.util.module_from_spec(SPEC)
with patch.object(sys, "path", [str(SCRIPT.parent), *sys.path]):
    SPEC.loader.exec_module(installer)


class PackageInstallerTest(unittest.TestCase):
    def test_local_catalog_preserves_repository_identity_and_installed_version(self):
        search = ("first/widget 1-1 [installed]\n    Widget utility\n"
                  "second/widget 2-1 [installed: 1-1]\n    Alternative\n")
        with patch.object(installer, "pacman", side_effect=[("widget 1-1\n", ""), (search, "")]):
            entries = installer.official_catalog()
        self.assertEqual([(row["repository"], row["installed"], row["summary"]) for row in entries],
                         [("first", "1-1", "Widget utility"), ("second", "1-1", "Alternative")])

    def test_removal_catalog_and_review_use_the_installed_database(self):
        installed = "local/editor 1-1\n    Local editor\nlocal/editor-git 2-1 (editors)\n    Development build\n"
        with patch.object(installer, "pacman", side_effect=[("editor-git\n", ""), (installed, "")]):
            rows = installer.installed_catalog()
        self.assertEqual([(row["target"], row["repository"], row["installed"]) for row in rows],
                         [("editor", "Repositório", "1-1"), ("editor-git", "AUR / local", "2-1")])
        versions = {"editor": "1-1", "editor-git": "2-1", "private-lib": "3-1"}
        with patch.object(installer, "installed_versions", return_value=versions), \
                patch.object(installer, "pacman", side_effect=[("editor\t1-1\neditor-git\t2-1\nprivate-lib\t3-1\n", ""),
                                                             ("editor-git\n", "")]) as query, \
                patch.object(installer.shutil, "which", side_effect=lambda path: path):
            plan = installer.removal_plan("arch", ["editor", "editor-git"])
        self.assertTrue(plan["canLaunch"])
        self.assertEqual([row["target"] for row in plan["rows"]], ["editor", "editor-git", "private-lib"])
        query.assert_any_call("-Rsp", "--print-format", "%n\t%v", "--", "editor", "editor-git",
                              include_resolution_errors=True)
        with patch.object(installer, "installed_versions", return_value=versions), \
                patch.object(installer, "pacman", side_effect=installer.RequestError("breaks dependency")):
            blocked = installer.removal_plan("arch", ["editor"])
        self.assertFalse(blocked["canLaunch"])
        self.assertIn("breaks dependency", blocked["notes"])

    def test_removal_rechecks_after_authentication_and_executes_the_review_without_a_prompt(self):
        plan = {"review": "original", "canLaunch": True, "notes": "",
                "rows": [{"name": "test-app"}, {"name": "test-dependency"}]}
        with patch.object(installer, "transaction_lock", side_effect=nullcontext), \
                patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)), \
                patch.object(installer, "run_transaction") as mutation, \
                patch.object(installer, "installed_versions", return_value={}), \
                patch.object(installer, "removal_plan", side_effect=[plan, dict(plan, review="changed"), plan, plan]):
            with self.assertRaisesRegex(installer.RequestError, "plano de remoção mudou"):
                installer.remove("arch", "original", ["test-app"])
            mutation.assert_not_called()
            installer.remove("arch", "original", ["test-app"])
            mutation.assert_called_once_with(
                [installer.SUDO, "-n", "--", installer.PACMAN, "-R", "--color", "never", "--noconfirm",
                 "--", "test-app", "test-dependency"], "remove-arch", operation="remoção")

    def test_cached_aur_browse_and_details_work_offline_and_keep_stale_data(self):
        catalog = installer.aur_catalog
        rows = [
            {"Name": "polo", "Version": "2-1", "Description": "File manager",
             "PackageBase": "polo", "NumVotes": 1, "Popularity": 2, "Depends": ["glibc"]},
            {"Name": "fastfetch", "Version": "3-1", "Description": "Mostra informações do computador",
             "PackageBase": "fastfetch", "NumVotes": 4, "Popularity": 8},
        ]
        archive = gzip.compress(("[\n" + ",\n".join(json.dumps(row) for row in rows) + "\n]\n").encode())
        with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, XDG_CACHE_HOME=tmp):
            with patch.object(catalog, "urlopen", return_value=io.BytesIO(archive)):
                revision = catalog.refresh(installer.AUR)
            with (patch.object(installer, "aur_rpc", side_effect=AssertionError("Unexpected network lookup")),
                  patch.object(installer, "installed_versions", return_value={"polo": "1-1"})):
                self.assertEqual(installer.aur_search("po")[0]["name"], "polo")
                self.assertEqual(installer.aur_search("INFORMAÇÕES")[0]["name"], "fastfetch")
                details = installer.aur_details("aur/polo")
                self.assertEqual((details["installed"], details["requires"]), ("1-1", "glibc"))
            os.utime(catalog.cache_path(), (1, 1))
            with patch.object(catalog, "urlopen", side_effect=URLError("offline")):
                stale = catalog.refresh(installer.AUR)
            self.assertNotEqual(stale["revision"], revision["revision"])
            self.assertEqual(catalog.details("polo")["Version"], "2-1")
            with patch.object(catalog, "urlopen", return_value=io.BytesIO(gzip.compress(b"[\n"))):
                self.assertEqual(catalog.refresh(installer.AUR), stale)
            self.assertEqual(catalog.search("po")[0]["Name"], "polo")

    def test_cold_broad_aur_search_uses_name_lookup_and_limits_output(self):
        rows = [{"Name": f"po-test-{i:03}", "Version": "1-1", "Description": ""}
                for i in range(300)]
        with (patch.object(installer.aur_catalog, "search", return_value=None),
              patch.object(installer, "installed_versions", return_value={}),
              patch.object(installer, "aur_rpc", return_value=rows) as rpc):
            result = installer.aur_search("po")
        rpc.assert_called_once_with("search/po?by=name")
        self.assertEqual(len(result), 250)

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
            with self.subTest(source=source, target=target), patch.object(installer.subprocess, "run") as run:
                with self.assertRaises(installer.RequestError):
                    installer.launch(source, "a" * 64, [target], "eDP-1")
                run.assert_not_called()
        rows = {"widget-git": {"Version": "1-1", "LastModified": 11}}
        with patch.object(installer, "aur_info", return_value=rows):
            first = installer.installation_plan("aur", ["aur/widget-git"])
            rows["widget-git"]["LastModified"] += 1
            second = installer.installation_plan("aur", ["aur/widget-git"])
            self.assertNotEqual(first["review"], second["review"])
            with self.assertRaises(installer.RequestError):
                installer.installation_plan("aur", ["aur/unlisted"])

    def test_detected_aur_conflict_blocks_automatic_installation(self):
        rows = {"widget-git": {"Version": "1-1", "LastModified": 11, "Conflicts": ["widget"]}}
        with (patch.object(installer, "aur_info", return_value=rows),
              patch.object(installer, "installed_conflicts", return_value=["widget"])):
            plan = installer.installation_plan("aur", ["aur/widget-git"])
        self.assertFalse(plan["canLaunch"])
        self.assertEqual(plan["conflicts"], ["widget-git · widget"])

    def test_terminal_requests_launch_scoped_rules_and_passes_only_qualified_targets(self):
        with (patch.object(installer.shutil, "which", return_value=installer.TERMINAL),
              patch.object(installer, "terminal_geometry", return_value=(806, 428, "eDP-1")),
              patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess(
                  [], 0, "ok\n", "")) as run):
            self.assertEqual(installer.launch("official", "a" * 64, ["extra/widget"], "eDP-1"),
                             {"started": True})
            reviewed = run.call_args.args[0][2]
            self.assertIn("install official " + "a" * 64 + " extra/widget", reviewed)
            installer.launch("aur", None, ["aur/widget-bin"], "eDP-1")
        broker, dispatch, expression = run.call_args.args[0]
        self.assertEqual((broker, dispatch), (installer.HYPRCTL, "dispatch"))
        self.assertIn("float = true, center = true, size = {806, 428}", expression)
        self.assertIn('monitor = "eDP-1"', expression)
        self.assertIn("install-curated aur/widget-bin", expression)
        self.assertNotIn("--hold", expression)

    def test_update_handoff_has_no_package_or_review_arguments(self):
        with (patch.object(installer.sys, "argv", ["installer", "launch-update", "--monitor", "DP-2"]),
              patch.object(installer, "launch_terminal", return_value={"started": True}) as launch,
              patch("builtins.print")):
            self.assertEqual(installer.main(), 0)
            launch.assert_called_once_with("DP-2", "Atualizar · MyArch", ["update"])

    def test_update_scopes_lock_authentication_and_independent_failures(self):
        with (tempfile.TemporaryDirectory() as runtime,
              patch.dict(installer.os.environ, XDG_RUNTIME_DIR=runtime),
              patch.object(installer.os, "geteuid", return_value=1000),
              patch.object(installer.sys.stdin, "isatty", return_value=True),
              patch.object(installer.shutil, "which", side_effect=lambda name: name),
              patch.object(installer, "preserve_desktop_defaults", side_effect=nullcontext) as guard,
              patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess([], 1)) as run,
              patch.object(installer, "run_transaction") as transaction,
              patch.object(installer, "update_themes") as themes,
              patch("builtins.print")):
            with installer.transaction_lock(), self.assertRaisesRegex(installer.RequestError, "em andamento"):
                installer.update()
            run.assert_not_called()
            with self.assertRaisesRegex(installer.RequestError, "sudo"):
                installer.update()
            run.assert_called_once_with([installer.SUDO, "-v"], check=False)
            transaction.assert_not_called()
            themes.assert_not_called()
            run.return_value = subprocess.CompletedProcess([], 0)
            transaction.side_effect = [None, installer.RequestError("failed"), None, None]
            with self.assertRaisesRegex(installer.RequestError, "Flatpak · usuário"):
                installer.update()
            guard.assert_called_once_with()
            arch, user, system, mise = [call.args[0] for call in transaction.call_args_list]
            self.assertEqual(arch[:2], [installer.YAY, "-Syu"])
            self.assertIn("--sudoflags=-n", arch)
            self.assertIn("--noconfirm", arch)
            for command, scope in ((user, "--user"), (system, "--system")):
                self.assertEqual(command, [installer.flatpak_backend.FLATPAK, "update", scope, "--noninteractive", "-y"])
            self.assertEqual(mise, ["mise", "upgrade", "--global", "--yes"])
            themes.assert_called_once_with()

    def test_update_falls_back_to_full_pacman_upgrade_and_reports_theme_errors(self):
        with (patch.object(installer, "transaction_lock", side_effect=nullcontext),
              patch.object(installer, "preserve_desktop_defaults", side_effect=nullcontext),
              patch.object(installer.shutil, "which", return_value=None),
              patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)),
              patch.object(installer, "run_transaction") as transaction,
              patch.object(installer.theme_catalog, "refresh_palettes", side_effect=ValueError("offline")),
              patch("builtins.print")):
            with self.assertRaisesRegex(installer.RequestError, "Temas MyArch"):
                installer.update()
            transaction.assert_called_once()
            self.assertEqual(transaction.call_args.args[0][:5], [installer.SUDO, "-n", "--", installer.PACMAN, "-Syu"])

    def test_terminal_sizes_to_requested_output_and_focused_fallback(self):
        outputs = [
            {"name": "notebook", "width": 1920, "height": 1200, "scale": 1.25, "transform": 0,
             "reserved": [0, 44, 0, 0], "focused": False},
            {"name": "portrait", "width": 1920, "height": 1080, "scale": 2, "transform": 1,
             "reserved": [10, 0, 0, 0], "focused": True},
        ]
        with patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess(
                [], 0, json.dumps(outputs), "")):
            self.assertEqual(installer.terminal_geometry("notebook"), (806, 428, "notebook"))
            self.assertEqual(installer.terminal_geometry("removed"), (504, 472, "portrait"))

    def test_flatpak_reviews_and_installs_resolved_refs_in_a_private_user_store(self):
        backend = installer.flatpak_backend
        if not shutil.which(backend.FLATPAK):
            self.skipTest("Flatpak is unavailable")
        arch = subprocess.check_output([backend.FLATPAK, "--default-arch"], text=True).strip()
        target = f"fixture/app/org.myarch.Test/{arch}/stable"
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            home = root / "user"
            with patch.dict(os.environ, FLATPAK_USER_DIR=str(home), LC_ALL="pt_BR.UTF-8",
                            LANGUAGE="pt_BR:pt"):
                try:
                    backend.open_installation()
                except backend.FlatpakError as error:
                    self.skipTest(str(error))
                self.assertEqual(backend.catalog(), {"rows": [], "needsRemote": True})
                for kind, name, args in (("Runtime", "org.myarch.Runtime", ["--runtime"]),
                                         ("Application", "org.myarch.Test", [])):
                    build = root / kind
                    (build / "files").mkdir(parents=True)
                    (build / "export").mkdir()
                    payload = (build / "usr") if args else (build / "files/bin")
                    payload.mkdir()
                    (payload / "fixture").write_text("#!/bin/sh\nexit 0\n")
                    (payload / "fixture").chmod(0o755)
                    runtime = f"org.myarch.Runtime/{arch}/stable"
                    (build / "metadata").write_text(
                        f"[{kind}]\nname={name}\nruntime={runtime}\nsdk={runtime}\n"
                        "command=fixture\n\n[Context]\nsockets=wayland;\n")
                    subprocess.run([backend.FLATPAK, "build-export", *args, f"--arch={arch}",
                                    str(root / "repo"), str(build), "stable"],
                                   check=True, capture_output=True, timeout=15)
                backend.command("remote-add", "--no-gpg-verify", "fixture", (root / "repo").as_uri())
                self.assertEqual(backend.catalog()["rows"][0]["target"], target)
                self.assertEqual(backend.catalog(fresh=True)["rows"][0]["target"], target)
                self.assertEqual(backend.details(target)["sockets"], "wayland")
                rows = backend.transaction([target])
                self.assertEqual([row["kind"] for row in rows], ["runtime", "app"])
                reviewed = installer.review_signature("flatpak", rows)
                with self.assertRaisesRegex(backend.FlatpakError, "plano Flatpak mudou"):
                    backend.transaction([target], approve=lambda rows: False)
                self.assertEqual(backend.command("list", "--columns=ref").strip(), "")
                backend.transaction([target],
                                    approve=lambda rows: installer.review_signature("flatpak", rows) == reviewed)
                self.assertIn("org.myarch.Runtime", backend.command("list", "--runtime", "--columns=ref"))
                self.assertEqual(backend.catalog()["rows"][0]["installed"], "stable")
                self.assertEqual(backend.transaction([target]), [])
                removal_target = f"user/app/org.myarch.Test/{arch}/stable"
                self.assertEqual(next(row for row in backend.removal_catalog()
                                      if row["target"] == removal_target)["repository"], "Usuário")
                self.assertEqual(backend.removal_details(removal_target)["sockets"], "wayland")
                rows = backend.uninstall([removal_target])
                self.assertEqual([row["target"] for row in rows], [removal_target])
                self.assertEqual(rows[0]["action"], "uninstall")
                self.assertTrue(rows[0]["commit"])
                with self.assertRaisesRegex(backend.FlatpakError, "plano Flatpak mudou"):
                    backend.uninstall([removal_target], approve=lambda rows: False)
                self.assertIn("org.myarch.Test", backend.command("list", "--app", "--columns=ref"))
                signature = installer.review_signature("flatpak", rows)
                backend.uninstall([removal_target],
                                  approve=lambda rows: installer.review_signature("flatpak", rows) == signature)
                self.assertNotIn("org.myarch.Test", backend.command("list", "--app", "--columns=ref"))
                self.assertIn("org.myarch.Runtime", backend.command("list", "--runtime", "--columns=ref"))

    def test_terminal_waits_for_one_key_and_preserves_the_transaction_status(self):
        driver = """
import sys
import package_installer as installer

def transaction(args):
    if args.source == "aur":
        raise installer.RequestError("Resultado de erro")
    if args.targets == ["extra/cancelled"]:
        raise KeyboardInterrupt
    installer.print_status("Instalação concluída", installer.SUCCESS)

installer.dispatch = transaction
sys.exit(installer.main())
"""
        cases = [
            ("official", "extra/widget", "Instalação concluída", 32, 0),
            ("aur", "aur/widget", "Resultado de erro", 31, 1),
            ("official", "extra/cancelled", "Instalação interrompida.", 33, 130),
        ]
        prompt = b"Pressione qualquer tecla para fechar"
        env = dict(os.environ, TERM="xterm-256color")
        env.pop("NO_COLOR", None)
        for source, target, message, color, expected in cases:
            with self.subTest(source=source, target=target):
                reader, writer = pty.openpty()
                try:
                    with subprocess.Popen([sys.executable, "-c", driver, "install", source, "a" * 64, target],
                                          cwd=SCRIPT.parent, env=env, stdin=writer, stdout=writer,
                                          stderr=writer) as process:
                        try:
                            output = b""
                            while prompt not in output:
                                self.assertTrue(select.select([reader], [], [], 3)[0], output.decode())
                                output += os.read(reader, 4096)
                            self.assertIn(message.encode(), output)
                            self.assertIn(f"\x1b[0;1;{color}m".encode(), output)
                            self.assertIn(b"\x1b[0;1;36m\r\n" + prompt, output)
                            self.assertIsNone(process.poll())
                            os.write(reader, b"q")
                            self.assertEqual(process.wait(timeout=3), expected)
                        finally:
                            if process.poll() is None:
                                process.kill()
                finally:
                    os.close(reader)
                    os.close(writer)

    def test_terminal_rechecks_review_and_authenticates_before_running_without_prompts(self):
        for source, target, first in (("official", "extra/widget", installer.SUDO),
                                      ("aur", "aur/widget", installer.YAY)):
            with (self.subTest(source=source), tempfile.TemporaryDirectory() as runtime,
                  patch.dict(installer.os.environ, XDG_RUNTIME_DIR=runtime),
                  patch.object(installer.os, "geteuid", return_value=1000),
                  patch.object(installer.sys.stdin, "isatty", return_value=True),
                  patch.object(installer, "installation_plan", return_value={"review": "new", "canLaunch": True}),
                  patch.object(installer, "installed_versions", return_value={"widget": "2-1"}),
                  patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)) as run,
                  patch.object(installer, "run_transaction") as transaction,
                  patch.object(installer, "preserve_desktop_defaults", side_effect=nullcontext),
                  patch.object(installer, "use_color", return_value=True),
                  patch("builtins.print")):
                with self.assertRaises(installer.RequestError):
                    installer.install(source, "old", [target])
                run.assert_not_called()
                transaction.assert_not_called()
                installer.install(source, "new", [target])
                run.assert_called_once_with([installer.SUDO, "-v"], check=False)
                command, transaction_source = transaction.call_args.args
                self.assertEqual(transaction_source, source)
                self.assertEqual(command[0], first)
                self.assertEqual(command[-2:], ["--", target])
                self.assertIn("--noconfirm", command)
                self.assertEqual(command[command.index("--color") + 1], "always")
                self.assertNotIn("-Sy", command)
                self.assertNotIn("-y", command)
                if source == "aur":
                    self.assertIn("--sudoflags=-n", command)
                    self.assertEqual(command[command.index("--sudo") + 1], installer.SUDO_WITHOUT_PROMPT)
                    self.assertNotIn("--useask", command)
                else:
                    self.assertEqual(command[1:4], ["-n", "--", installer.PACMAN])

    def test_curated_transactions_skip_installed_packages_and_gate_authentication(self):
        with (tempfile.TemporaryDirectory() as runtime,
              patch.dict(installer.os.environ, XDG_RUNTIME_DIR=runtime),
              patch.object(installer.os, "geteuid", return_value=1000),
              patch.object(installer.sys.stdin, "isatty", return_value=True),
              patch.object(installer, "installed_versions") as installed,
              patch.object(installer, "installation_plan") as plan,
              patch.object(installer, "preserve_desktop_defaults", side_effect=nullcontext) as guard,
              patch.object(installer.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)) as run,
              patch.object(installer, "run_transaction") as transaction,
              patch("builtins.print")):
            installed.return_value = {"widget": "1"}
            installer.install("official", None, ["extra/widget"])
            plan.assert_not_called()
            installed.return_value = {}
            plan.return_value = {"canLaunch": False, "conflicts": ["other"]}
            with self.assertRaisesRegex(installer.RequestError, "Conflitos"):
                installer.install("official", None, ["extra/widget"])
            run.assert_not_called()
            transaction.assert_not_called()
            plan.return_value = {"canLaunch": True, "conflicts": []}
            installed.side_effect = [{}, {"widget": "1"}]
            installer.install("official", None, ["extra/widget"])
            run.assert_called_once_with([installer.SUDO, "-v"], check=False)
            guard.assert_called_once_with()
            self.assertEqual(transaction.call_args.args[0][-1], "extra/widget")

    def test_native_colors_are_streamed_to_the_terminal_and_removed_from_the_log(self):
        chunks = [b"\x1b[?25lDownloading \x1b", b"[1;3", b"4mwidget\x1b[0m\n\x1b[?25h"]
        child = subprocess.Popen
        display = io.BytesIO()
        with (tempfile.TemporaryDirectory() as state,
              patch.dict(os.environ, XDG_STATE_HOME=state),
              patch.object(installer.sys, "stdout", autospec=True) as stdout,
              patch.object(installer.subprocess, "Popen", wraps=child) as run):
            stdout.buffer = display
            code = f"import os,time\nfor chunk in {chunks!r}:\n    os.write(1, chunk)\n    time.sleep(.05)"
            installer.run_transaction([sys.executable, "-c", code], "official")
            log = Path(state) / "myarchlinux/packages/official.log"
            self.assertEqual(log.read_bytes(), b"Downloading widget\n")
            self.assertEqual(display.getvalue(), b"".join(chunks))
            self.assertIs(run.call_args.kwargs["stdin"], subprocess.DEVNULL)

    def test_status_is_plain_when_redirected_or_when_color_is_disabled(self):
        for env, isatty in (({"TERM": "foot"}, False), ({}, True), ({"TERM": "dumb"}, True),
                            ({"TERM": "foot", "NO_COLOR": ""}, True)):
            with self.subTest(env=env, isatty=isatty):
                output = io.StringIO()
                with patch.dict(os.environ, env, clear=True), patch.object(output, "isatty", return_value=isatty):
                    installer.print_status("Aguardando", installer.ACCENT, output)
                self.assertEqual(output.getvalue(), "Aguardando\n")
