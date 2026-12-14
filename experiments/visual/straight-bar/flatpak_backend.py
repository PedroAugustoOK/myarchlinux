"""Read and resolve Flatpak applications in the current user's installation."""

import json
import os
import re
import subprocess
import time
from pathlib import Path

FLATPAK = "/usr/bin/flatpak"
FLATHUB = "https://dl.flathub.org/repo/flathub.flatpakrepo"
APPSTREAM_AGE = 86400
PART = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.-]*\Z")


class FlatpakError(Exception):
    pass


def application_target(target):
    parts = target.split("/")
    if len(parts) != 5 or parts[1] != "app" or not all(PART.fullmatch(part) for part in parts):
        raise FlatpakError("Referência de aplicativo Flatpak inválida.")
    return parts[0], "/".join(parts[1:])


def open_installation():
    try:
        import gi
        gi.require_version("Flatpak", "1.0")
        from gi.repository import Flatpak, GLib
    except (ImportError, ValueError) as error:
        raise FlatpakError("Instale flatpak e python-gobject para usar esta fonte.") from error
    try:
        return Flatpak, GLib, Flatpak.Installation.new_user()
    except GLib.Error as error:
        raise FlatpakError(error.message) from error


def command(*args, env=None):
    try:
        result = subprocess.run([FLATPAK, "--user", *args], check=False, capture_output=True,
                                text=True, encoding="utf-8", errors="replace", timeout=60, env=env)
    except subprocess.TimeoutExpired as error:
        raise FlatpakError("O Flatpak demorou para responder. Tente novamente.") from error
    except FileNotFoundError as error:
        raise FlatpakError("Instale o Flatpak para usar esta fonte.") from error
    if result.returncode:
        raise FlatpakError(result.stderr.strip() or "O comando Flatpak falhou.")
    return result.stdout


def available_remotes(installation):
    return {remote.get_name(): remote for remote in installation.list_remotes()
            if not remote.get_disabled() and not remote.get_noenumerate()}


def installed_apps(flatpak, installation):
    return {ref.format_ref(): ref for ref in installation.list_installed_refs_by_kind(flatpak.RefKind.APP)}


def catalog(fresh=False):
    flatpak, glib, installation = open_installation()
    try:
        if not available_remotes(installation):
            return {"rows": [], "needsRemote": True}
        installed = installed_apps(flatpak, installation)
    except glib.Error as error:
        raise FlatpakError(error.message) from error
    args = ("remote-ls", "--app", "--arch=" + flatpak.get_default_arch(), "--json",
            "--columns=name,description,application,version,branch,arch,origin")
    # Flatpak derives JSON keys from translated column labels.
    env = dict(os.environ, LC_ALL="C.UTF-8")
    if fresh:
        data = json.loads(command(*args, env=env) or "[]")
    else:
        try:
            data = json.loads(command(*args, "--cached", env=env) or "[]")
        except FlatpakError:
            data = []
        if not data:
            data = json.loads(command(*args, env=env) or "[]")
    rows = []
    for row in data:
        repository, name = row["origin"], row["application_id"]
        architecture, branch = row["arch"], row["branch"]
        ref = f"app/{name}/{architecture}/{branch}"
        current = installed.get(ref)
        rows.append({"target": f"{repository}/{ref}", "name": row.get("name") or name,
                     "applicationId": name, "summary": row.get("description") or "",
                     "architecture": architecture, "version": row.get("version") or "",
                     "repository": repository, "branch": branch,
                     "installed": (current.get_appdata_version() or branch)
                     if current is not None else ""})
    rows.sort(key=lambda row: (row["name"].casefold(), row["target"]))
    return {"rows": rows, "needsRemote": False}


def refresh():
    flatpak, glib, installation = open_installation()
    try:
        remotes = available_remotes(installation)
    except glib.Error as error:
        raise FlatpakError(error.message) from error
    age_limit = time.time() - APPSTREAM_AGE
    changed = False
    for name, remote in remotes.items():
        stamp = Path(remote.get_appstream_timestamp(flatpak.get_default_arch()).get_path())
        if not stamp.exists() or stamp.stat().st_mtime < age_limit:
            command("update", "--appstream", "--noninteractive", "--", name)
            changed = True
    if changed:
        catalog(fresh=True)
    return {"updated": changed}


def setup():
    _, glib, installation = open_installation()
    command("remote-add", "--if-not-exists", "flathub", FLATHUB)
    installation.drop_caches()
    try:
        remote = installation.get_remote_by_name("flathub")
        if not remote.get_gpg_verify() or "flathub" not in available_remotes(installation):
            raise FlatpakError("A fonte Flathub existente está desativada ou sem verificação de assinatura.")
    except glib.Error as error:
        raise FlatpakError(error.message) from error
    return {"added": True}


def details(target):
    remote, ref = application_target(target)
    _, name, arch, branch = ref.split("/")
    flatpak, glib, installation = open_installation()
    try:
        flags = flatpak.QueryFlags.ONLY_CACHED
        try:
            entry = installation.fetch_remote_ref_sync_full(
                remote, flatpak.RefKind.APP, name, arch, branch, flags)
        except glib.Error:
            entry = installation.fetch_remote_ref_sync(remote, flatpak.RefKind.APP, name, arch, branch)
        values = {}
        if data := entry.get_metadata():
            metadata = glib.KeyFile()
            metadata.load_from_bytes(data, glib.KeyFileFlags.NONE)
            for key, group in (("runtime", "Application"), ("filesystems", "Context"),
                               ("sockets", "Context"), ("shared", "Context"), ("devices", "Context")):
                try:
                    values[key] = metadata.get_string(group, key).replace(";", " ").strip()
                except glib.Error:
                    pass
        return dict(values, download=glib.format_size(entry.get_download_size()),
                    size=glib.format_size(entry.get_installed_size()))
    except glib.Error as error:
        raise FlatpakError(error.message) from error


def operation_row(operation):
    ref = operation.get_ref()
    kind, name, _, branch = ref.split("/")
    remote = operation.get_remote()
    return {"target": f"{remote}/{ref}", "repository": remote, "name": name,
            "version": branch, "commit": operation.get_commit(), "kind": kind,
            "action": operation.get_operation_type().value_nick,
            "download": operation.get_download_size()}


def signature_fields(rows):
    return sorted((row["target"], row["action"], row["commit"] or "") for row in rows)


def transaction(targets, approve=None, started=None, progressed=None):
    selected = [application_target(target) for target in targets]
    if len({ref for _, ref in selected}) != len(selected):
        raise FlatpakError("Selecione apenas uma fonte para cada referência Flatpak.")
    flatpak, glib, installation = open_installation()
    rows = []
    resolved = False
    issue = ""

    def ready(transaction):
        nonlocal resolved, rows, issue
        rows = [operation_row(operation) for operation in transaction.get_operations()]
        resolved = True
        if any(row["action"] not in ("install", "update") or not row["commit"] for row in rows):
            issue = "O Flatpak propôs operações fora do escopo de instalação."
            return False
        if approve is None:
            return False
        if not approve(rows):
            issue = "O plano Flatpak mudou. Revise a seleção no MyArch."
            return False
        return True

    def new_operation(_, operation, progress):
        row = operation_row(operation)
        if started is not None:
            started(row)
        if progressed is not None:
            last_bucket = 0

            def changed(progress):
                nonlocal last_bucket
                percent = progress.get_progress()
                bucket = percent // 20
                if not progress.get_is_estimating() and last_bucket < bucket < 5:
                    last_bucket = bucket
                    progressed(row, percent)

            progress.set_update_frequency(1000)
            progress.connect("changed", changed)

    try:
        installed = installed_apps(flatpak, installation)
        pending = []
        for remote, ref in selected:
            if ref in installed:
                if installed[ref].get_origin() != remote:
                    raise FlatpakError(f"O aplicativo {ref.split('/')[1]} já vem de outra fonte.")
                continue
            pending.append((remote, ref))
        if not pending:
            if approve is not None:
                raise FlatpakError("O plano Flatpak mudou. Revise a seleção no MyArch.")
            return rows

        transaction = flatpak.Transaction.new_for_installation(installation)
        transaction.set_no_interaction(True)
        transaction.set_include_unused_uninstall_ops(False)
        transaction.connect("add-new-remote", lambda *_: False)
        transaction.connect("ready-pre-auth", ready)
        if started is not None or progressed is not None:
            transaction.connect("new-operation", new_operation)
        for remote, ref in pending:
            transaction.add_install(remote, ref, None)
        transaction.run()
        if approve is not None:
            installed = installed_apps(flatpak, installation)
            if any(ref not in installed or installed[ref].get_origin() != remote for remote, ref in pending):
                raise FlatpakError("A instalação não confirmou todos os aplicativos selecionados.")
    except glib.Error as error:
        if issue:
            raise FlatpakError(issue) from error
        if not (approve is None and resolved and error.matches(flatpak.Error.quark(), flatpak.Error.ABORTED)):
            raise FlatpakError(error.message) from error
    return rows
