"""Query Arch and Flatpak packages and run confirmed requests in a terminal."""

import argparse
import fcntl
import hashlib
import json
import os
import re
import shlex
import shutil
import sqlite3
import subprocess
import sys
import termios
import tty
from contextlib import contextmanager
from datetime import UTC, datetime
from pathlib import Path
from urllib.error import URLError
from urllib.parse import quote, urlencode
from urllib.request import Request, urlopen

import aur_catalog
import flatpak_backend
import theme_catalog
from output_geometry import monitor_for, usable_size

PACMAN = "/usr/bin/pacman"
YAY = "/usr/bin/yay"
SUDO = "/usr/bin/sudo"
SUDO_WITHOUT_PROMPT = str(Path(__file__).resolve().with_name("package_sudo.sh"))
TERMINAL = "/usr/bin/foot"
HYPRCTL = "/usr/bin/hyprctl"
DEFAULT_APPS = Path(__file__).resolve().parent.parent / "hyprland/default_apps.py"
AUR = "https://aur.archlinux.org"
IDENTIFIER = re.compile(r"[a-zA-Z0-9_@+.][a-zA-Z0-9_@+.-]*\Z")
DEPENDENCY_NAME = re.compile(r"^[^<>=]+")
MAX_TARGETS = 64
ACCENT = 34
CUE = 36
SUCCESS = 32
WARNING = 33
ERROR = 31
TERMINAL_CSI = re.compile(rb"\x1b\[[0-?]*[ -/]*[@-~]")
PARTIAL_CSI = re.compile(rb"\x1b(?:\[[0-?]{0,96}[ -/]{0,16})?\Z")


class RequestError(Exception):
    pass


class BroadSearch(RequestError):
    pass


def identifier(name):
    if not IDENTIFIER.fullmatch(name) or name in {".", ".."}:
        raise RequestError("Identificador de pacote ou repositório inválido.")
    return name


def targets_for(source, targets):
    if not 1 <= len(targets) <= MAX_TARGETS or len(set(targets)) != len(targets):
        raise RequestError(f"Marque de 1 a {MAX_TARGETS} pacotes distintos.")
    for target in targets:
        if source == "flatpak":
            flatpak_backend.application_target(target)
            continue
        repo, slash, name = target.partition("/")
        if not slash or (source == "aur") != (repo == "aur"):
            raise RequestError("Origem do pacote incompatível.")
        identifier(repo)
        identifier(name)
    return targets


def pacman(*args, accepted=(0,), include_resolution_errors=False):
    result = subprocess.run([PACMAN, *args], check=False, capture_output=True, text=True,
                            encoding="utf-8", errors="replace", timeout=15,
                            env=dict(os.environ, LC_ALL="C"))
    if result.returncode not in accepted or (result.returncode == 1 and result.stderr.strip()):
        message = result.stderr.strip() or "A consulta ao pacman falhou."
        if include_resolution_errors and result.stdout.strip():
            lines = result.stdout.strip().splitlines()
            message += "\n" + "\n".join(lines[:20])
            if len(lines) > 20:
                message += f"\nMais {len(lines) - 20} ocorrências."
        raise RequestError(message)
    return result.stdout, result.stderr


def installed_versions():
    return dict(line.split(maxsplit=1) for line in pacman("-Q", accepted=(0, 1))[0].splitlines())


def official_catalog():
    installed = installed_versions()
    # A dot matches every package name. pacman returns repositories in configured order.
    output, _ = pacman("-Ss", ".", accepted=(0, 1))
    entries = []
    for line in output.splitlines():
        if line.startswith("    ") and entries:
            entries[-1]["summary"] = line.strip()
        elif line and not line[0].isspace():
            target, version, *_ = line.split()
            repo, name = target.split("/", 1)
            entries.append({"repository": repo, "name": name, "version": version,
                            "installed": installed.get(name, ""), "summary": ""})
    return entries


def installed_catalog():
    foreign = set(pacman("-Qmq", accepted=(0, 1))[0].splitlines())
    output, _ = pacman("-Qs", ".", accepted=(0, 1))
    rows = []
    for line in output.splitlines():
        if line.startswith("    ") and rows:
            rows[-1]["summary"] = line.strip()
        elif line.startswith("local/"):
            target, version, *_ = line.split()
            name = target.removeprefix("local/")
            rows.append({"target": name, "name": name, "version": version, "installed": version,
                         "repository": "AUR / local" if name in foreign else "Repositório", "summary": ""})
    return rows


def info_fields(output):
    fields = {}
    key = ""
    for line in output.splitlines():
        if line.startswith(" ") and key:
            fields[key] += "\n" + line.strip()
        elif line and not line[0].isspace():
            label, separator, value = line.partition(":")
            key = label.strip() if separator else ""
            if key:
                fields[key] = value.strip()
    return {key: value for key, value in fields.items() if value and value != "None"}


def installed_details(target):
    name = identifier(target)
    fields = info_fields(pacman("-Qi", "--", name)[0])
    if fields.get("Name") != name:
        raise RequestError("O pacote selecionado não está instalado.")
    keys = {"version": "Version", "summary": "Description", "architecture": "Architecture",
            "sourceUrl": "URL", "license": "Licenses", "groups": "Groups", "provides": "Provides",
            "requires": "Depends On", "optional": "Optional Deps", "requiredBy": "Required By",
            "size": "Installed Size"}
    return dict({key: fields.get(label, "") for key, label in keys.items()},
                name=name, installed=fields.get("Version", ""))


def installed_conflicts(name, relations):
    requirements = [relation for relation in relations if (match := DEPENDENCY_NAME.match(relation))
                    and match.group() != name]
    if not requirements:
        return []
    missing, _ = pacman("-T", "--", *requirements, accepted=(0, 127))
    return [relation for relation in requirements if relation not in missing.splitlines()]


def official_details(target):
    repo, name = targets_for("official", [target])[0].split("/")
    fields = info_fields(pacman("-Si", "--", target)[0])
    if fields.get("Name") != name or fields.get("Repository") != repo:
        raise RequestError("O pacote não está no repositório selecionado.")
    keys = {
        "version": "Version", "summary": "Description", "architecture": "Architecture",
        "sourceUrl": "URL", "license": "Licenses", "groups": "Groups",
        "provides": "Provides", "replaces": "Replaces", "conflicts": "Conflicts With",
        "requires": "Depends On", "optional": "Optional Deps", "download": "Download Size",
        "size": "Installed Size",
    }
    return dict({key: fields.get(label, "") for key, label in keys.items()},
                name=name, repository=repo, installed=installed_versions().get(name, ""),
                matchingConflicts=installed_conflicts(name, fields.get("Conflicts With", "").split()))


def aur_request(path, content_types, limit):
    request = Request(AUR + path, headers={"User-Agent": "MyArch-Package-Installer/1.0"})
    with urlopen(request, timeout=8) as response:
        if response.headers.get_content_type() not in content_types:
            raise RequestError("O AUR retornou um tipo de resposta inesperado.")
        data = response.read(limit + 1)
    if len(data) > limit:
        raise RequestError("A resposta do AUR ultrapassou o limite de leitura.")
    return data.decode("utf-8")


def aur_rpc(path):
    payload = json.loads(aur_request("/rpc/v5/" + path, {"application/json"}, 3_000_000))
    if payload.get("type") == "error":
        if payload.get("error", "").startswith("Too many package results"):
            raise BroadSearch("Use mais letras para refinar a busca no AUR.")
        raise RequestError("A consulta ao AUR falhou: " + payload.get("error", ""))
    return payload["results"]


def aur_search(query):
    query = query.strip()
    if len(query) < 2:
        return []
    if len(query) > 120:
        raise RequestError("A busca no AUR aceita até 120 caracteres.")
    rows = aur_catalog.search(query)
    if rows is None:
        endpoint = "search/" + quote(query, safe="")
        if len(query) == 2:
            rows = aur_rpc(endpoint + "?by=name")
        else:
            try:
                rows = aur_rpc(endpoint + "?by=name-desc")
            except BroadSearch:
                rows = aur_rpc(endpoint + "?by=name")
        term = query.casefold()
        rows.sort(key=lambda row: (row["Name"].casefold() != term,
                                   not row["Name"].casefold().startswith(term), row["Name"]))
        rows = rows[:aur_catalog.RESULT_LIMIT]
    installed = installed_versions()
    return [{"name": row["Name"], "repository": "aur", "version": row["Version"],
             "summary": row["Description"] or "", "installed": installed.get(row["Name"], "")}
            for row in rows]


def utc_date(timestamp):
    return datetime.fromtimestamp(timestamp, UTC).strftime("%d/%m/%Y") if timestamp else ""


def aur_info(names):
    return {row["Name"]: row for row in aur_rpc(
        "info?" + urlencode([("arg[]", name) for name in names]))}


def aur_details(target):
    name = targets_for("aur", [target])[0].split("/")[1]
    info = aur_catalog.details(name) or aur_info([name]).get(name)
    if not info:
        raise RequestError("O pacote não está disponível no AUR.")
    base = identifier(info["PackageBase"])
    groups = {
        "license": "License", "groups": "Groups", "provides": "Provides",
        "conflicts": "Conflicts", "replaces": "Replaces", "requires": "Depends",
        "optional": "OptDepends", "build": "MakeDepends", "check": "CheckDepends",
        "keywords": "Keywords",
    }
    return dict({key: ("\n" if key == "optional" else "  ").join(info.get(field, []))
                 for key, field in groups.items()}, name=name, repository="aur",
                base=base, version=info["Version"], summary=info.get("Description") or "",
                sourceUrl=info.get("URL") or "", maintainer=info.get("Maintainer") or "—",
                votes=f'{info["NumVotes"]} · {info["Popularity"]:.6f}',
                submitted=utc_date(info.get("FirstSubmitted")),
                modified=utc_date(info.get("LastModified")),
                outdated=utc_date(info.get("OutOfDate")),
                packageUrl=f"{AUR}/packages/{quote(name, safe='')}",
                installed=installed_versions().get(name, ""),
                matchingConflicts=installed_conflicts(name, info.get("Conflicts", [])))


def recipe(base):
    return aur_request("/cgit/aur.git/plain/PKGBUILD?" + urlencode({"h": identifier(base)}),
                       {"text/plain"}, 256_000)


def installation_plan(source, targets):
    targets_for(source, targets)
    conflicts = []
    if source == "flatpak":
        rows = flatpak_backend.transaction(targets)
        notes = ""
    elif source == "aur":
        names = [target.split("/")[1] for target in targets]
        available = aur_info(names)
        if any(name not in available for name in names):
            raise RequestError("A seleção contém pacotes que saíram do AUR.")
        for name in names:
            conflicts.extend(f"{name} · {item}" for item in
                             installed_conflicts(name, available[name].get("Conflicts", [])))
        rows = [{"repository": "aur", "name": name, "version": available[name]["Version"],
                 "modified": available[name]["LastModified"]} for name in names]
        notes = ""
    else:
        # Reject group names and implicit providers as direct user selections.
        info, _ = pacman("-Si", "--", *targets)
        selected = {f"{fields.get('Repository')}/{fields.get('Name')}": fields
                    for block in info.strip().split("\n\n") if (fields := info_fields(block))}
        if selected.keys() != set(targets):
            raise RequestError("O catálogo mudou. Reabra o instalador e revise a seleção.")
        output, notes = pacman("-Sp", "--needed", "--noconfirm",
                               "--print-format", "%r %n %v %s", "--", *targets)
        rows = []
        for line in output.splitlines():
            repo, name, version, size = line.split()
            rows.append({"repository": repo, "name": name, "version": version, "download": int(size)})
            fields = selected.get(f"{repo}/{name}", {})
            conflicts.extend(f"{name} · {item}" for item in
                             installed_conflicts(name, fields.get("Conflicts With", "").split()))
    return review_result(source, rows, notes.strip(), conflicts)


def review_result(source, rows, notes="", conflicts=()):
    tools = [TERMINAL, HYPRCTL]
    if source != "flatpak":
        tools.append(SUDO)
    if source == "aur":
        tools.extend((YAY, SUDO_WITHOUT_PROMPT))
    tools_ready = all(shutil.which(tool) for tool in tools)
    return {"rows": rows, "notes": notes, "review": review_signature(source, rows), "conflicts": list(conflicts),
            "toolsReady": tools_ready, "canLaunch": bool(rows) and tools_ready and not conflicts}


def validate_removal(source, targets):
    if not 1 <= len(targets) <= MAX_TARGETS or len(set(targets)) != len(targets):
        raise RequestError(f"Marque de 1 a {MAX_TARGETS} pacotes distintos.")
    for target in targets:
        if source == "flatpak":
            flatpak_backend.application_target(target)
        else:
            identifier(target)


def removal_plan(source, targets):
    validate_removal(source, targets)
    if source == "flatpak":
        try:
            return review_result(source, flatpak_backend.uninstall(targets))
        except flatpak_backend.FlatpakError as error:
            return review_result(source, [], str(error))

    installed = installed_versions()
    if any(target not in installed for target in targets):
        raise RequestError("A seleção mudou. Reabra a lista de pacotes instalados.")
    try:
        output, notes = pacman("-Rsp", "--print-format", "%n\t%v", "--", *targets, include_resolution_errors=True)
    except RequestError as error:
        return review_result(source, [], str(error))
    foreign = set(pacman("-Qmq", accepted=(0, 1))[0].splitlines())
    rows = []
    for line in output.splitlines():
        name, version = line.split("\t", 1)
        if installed.get(name) != version:
            raise RequestError("A lista de pacotes mudou. Revise a seleção no MyArch.")
        rows.append({"target": name, "repository": "AUR / local" if name in foreign else "Repositório",
                     "name": name, "version": version, "action": "remove"})
    if not set(targets).issubset(row["target"] for row in rows):
        raise RequestError("O pacman não confirmou todos os pacotes selecionados.")
    return review_result(source, rows, notes.strip())


def review_signature(source, rows):
    fields = flatpak_backend.signature_fields(rows) if source == "flatpak" else rows
    return hashlib.sha256(json.dumps(fields, sort_keys=True).encode()).hexdigest()


def use_color(stream):
    return stream.isatty() and (os.environ.get("TERM") or "dumb") != "dumb" and "NO_COLOR" not in os.environ


def print_status(message, color, stream=None):
    if stream is None:
        stream = sys.stdout
    if use_color(stream):
        message = f"\033[0;1;{color}m{message}\033[0m"
    print(message, file=stream, flush=True)


def run_transaction(command, source, *, operation="instalação"):
    state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
    directory = state / "myarchlinux/packages"
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    log_path = directory / f"{source}.log"
    fd = os.open(log_path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o600)
    with os.fdopen(fd, "wb", buffering=0) as log, subprocess.Popen(
            command, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT) as child:
        pending = b""
        while chunk := child.stdout.read1(8192):
            data = pending + chunk
            # A color or cursor sequence can span two reads from the pipe.
            match = PARTIAL_CSI.search(data)
            if match:
                data, pending = data[:match.start()], match[0]
            else:
                pending = b""
            log.write(TERMINAL_CSI.sub(b"", data))
            sys.stdout.buffer.write(chunk)
            sys.stdout.buffer.flush()
        status = child.wait()
    if status:
        raise RequestError(f"A {operation} terminou com erro ({status}). Registro: {log_path}")


@contextmanager
def preserve_desktop_defaults():
    def preferences(action, previous=None):
        result = subprocess.run([sys.executable, str(DEFAULT_APPS), action], input=previous,
                                check=True, capture_output=True, text=True, timeout=5)
        return result.stdout

    warning = "Não foi possível verificar os aplicativos padrão."
    try:
        previous = preferences("capture-defaults")
    except (OSError, subprocess.SubprocessError):
        print_status(warning, WARNING, sys.stderr)
        previous = None
    try:
        yield
    finally:
        if previous:
            try:
                preferences("preserve-defaults", previous)
            except (OSError, subprocess.SubprocessError):
                print_status(warning, WARNING, sys.stderr)


@contextmanager
def transaction_lock():
    if os.geteuid() == 0 or not sys.stdin.isatty():
        raise RequestError("Abra a operação em um terminal na sua conta de usuário.")
    lock = Path(os.environ["XDG_RUNTIME_DIR"]) / "myarch-package-installer.lock"
    fd = os.open(lock, os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW | os.O_CLOEXEC, 0o600)
    with os.fdopen(fd, "r+") as stream:
        try:
            fcntl.flock(stream, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError as error:
            raise RequestError("Já há uma operação de pacotes do MyArch em andamento.") from error
        yield


def yay_command(action, color):
    return [YAY, action, "--color", color, "--noconfirm", "--noremovemake",
            "--answerclean", "None", "--answerdiff", "None", "--answeredit", "None",
            "--sudoloop", "--sudo", SUDO_WITHOUT_PROMPT, "--sudoflags=-n",
            "--aururl", AUR, "--aurrpcurl", AUR + "/rpc"]


def install(source, review, targets):
    targets_for(source, targets)
    with transaction_lock():
        if source == "flatpak":
            print_status("MyArch · Flatpak", ACCENT)
            print_status("\nPreparando a instalação para esta conta…\n", ACCENT)
            with preserve_desktop_defaults():
                flatpak_backend.transaction(
                    targets, approve=lambda rows: review_signature(source, rows) == review,
                    started=lambda row: print_status(f"  Processando {row['name']} · {row['repository']}", ACCENT),
                    progressed=lambda row, percent: print(f"  {percent}% · {row['name']}", flush=True))
            print_status("\nInstalação concluída", SUCCESS)
            print("\n".join(f"  {target.split('/')[2]}" for target in targets), flush=True)
            return
        title = "AUR" if source == "aur" else "Pacotes oficiais"
        print_status(f"MyArch · {title}", ACCENT)
        print("\n".join(f"  {target}" for target in targets), flush=True)
        if review is None:
            name = targets[0].split("/")[1]
            version = installed_versions().get(name)
            if version:
                print_status(f"\nJá instalado · {name} {version}", SUCCESS)
                return
            print_status("\nVerificando o pacote…", ACCENT)
        plan = installation_plan(source, targets)
        if review is None:
            if plan["conflicts"]:
                raise RequestError("Conflitos com pacotes instalados: " + ", ".join(plan["conflicts"]))
            if not plan["canLaunch"]:
                raise RequestError("A instalação está indisponível para este pacote.")
        elif plan["review"] != review or not plan["canLaunch"]:
            raise RequestError("O plano mudou ou ficou indisponível. Revise a seleção no MyArch.")
        print_status("\nAutorização sudo", ACCENT)
        if subprocess.run([SUDO, "-v"], check=False).returncode:
            raise RequestError("A autenticação sudo não foi concluída.")
        color = "always" if use_color(sys.stdout) else "never"
        if source == "aur":
            print_status("\nPreparando e instalando pacotes do AUR…\n", ACCENT)
            command = [*yay_command("-S", color), "--needed", "--", *targets]
        else:
            print_status("\nInstalando pacotes oficiais…\n", ACCENT)
            command = [SUDO, "-n", "--", PACMAN, "-S", "--color", color, "--needed", "--noconfirm", "--", *targets]
        with preserve_desktop_defaults():
            run_transaction(command, source)
        versions = installed_versions()
        missing = [target for target in targets if target.split("/")[1] not in versions]
        if missing:
            raise RequestError("Pacotes não encontrados após a instalação: " + ", ".join(missing))
        print_status("\nInstalação concluída", SUCCESS)
        for target in targets:
            name = target.split("/")[1]
            print(f"  {name} {versions[name]}", flush=True)


def remove(source, review, targets):
    validate_removal(source, targets)
    with transaction_lock():
        print_status("MyArch · " + ("Remover Flatpaks" if source == "flatpak" else "Remover pacotes"), ACCENT)
        if source == "flatpak":
            flatpak_backend.uninstall(
                targets, approve=lambda rows: review_signature(source, rows) == review,
                started=lambda row: print_status(f"  Removendo {row['name']} · {row['repository']}", ACCENT))
        else:
            plan = removal_plan(source, targets)
            if not plan["canLaunch"] or plan["review"] != review:
                raise RequestError(plan["notes"] or "O plano de remoção mudou. Revise a seleção no MyArch.")
            print_status("\nAutorização sudo", ACCENT)
            if subprocess.run([SUDO, "-v"], check=False).returncode:
                raise RequestError("A autenticação sudo não foi concluída.")
            current = removal_plan(source, targets)
            if not current["canLaunch"] or current["review"] != review:
                raise RequestError("O plano de remoção mudou. Revise a seleção no MyArch.")
            # The review already includes the recursive closure. Pass it explicitly
            # so pacman cannot add unreviewed dependencies during the transaction.
            names = [row["name"] for row in current["rows"]]
            print_status("\nRemovendo os pacotes revisados…\n", ACCENT)
            color = "always" if use_color(sys.stdout) else "never"
            run_transaction([SUDO, "-n", "--", PACMAN, "-R", "--color", color, "--noconfirm", "--", *names],
                            "remove-arch", operation="remoção")
            installed = installed_versions()
            remaining = [name for name in names if name in installed]
            if remaining:
                raise RequestError("O pacman não confirmou a remoção de: " + ", ".join(remaining))
        print_status("\nRemoção concluída", SUCCESS)


def update_themes():
    changed = theme_catalog.refresh_palettes()
    print("  Seis paletas atualizadas." if changed else "  As seis paletas já estão em dia.", flush=True)
    if changed:
        shell = Path(__file__).resolve().with_name("shell.qml")
        try:
            result = subprocess.run(["/usr/bin/quickshell", "ipc", "-p", str(shell), "call", "theme", "refresh"],
                                    text=True, capture_output=True, timeout=5, check=True)
            if result.stdout.strip() == "true":
                return
        except (OSError, subprocess.SubprocessError):
            pass
        print_status("  As novas cores serão carregadas na próxima sessão.", WARNING)


def update():
    with transaction_lock():
        print_status("MyArch · Atualização do sistema", ACCENT)
        print_status("\nAutorização sudo", ACCENT)
        if subprocess.run([SUDO, "-v"], check=False).returncode:
            raise RequestError("A autenticação sudo não foi concluída.")

        failures = []

        def step(label, source, command):
            print_status(f"\n{label}\n", ACCENT)
            try:
                run_transaction(command, source, operation="atualização")
            except (RequestError, OSError, subprocess.SubprocessError) as error:
                failures.append(label)
                print_status(str(error), ERROR, sys.stderr)

        color = "always" if use_color(sys.stdout) else "never"
        with preserve_desktop_defaults():
            if shutil.which(YAY):
                step("Arch e AUR", "update-arch", yay_command("-Syu", color))
            else:
                print_status("AUR ignorado · yay não instalado.", WARNING)
                step("Arch", "update-arch", [SUDO, "-n", "--", PACMAN, "-Syu", "--color", color, "--noconfirm"])

            if shutil.which(flatpak_backend.FLATPAK):
                for scope, name in (("user", "usuário"), ("system", "sistema")):
                    step(f"Flatpak · {name}", f"update-flatpak-{scope}",
                         [flatpak_backend.FLATPAK, "update", f"--{scope}", "--noninteractive", "-y"])
            else:
                print_status("\nFlatpak ignorado · não instalado.", WARNING)

        mise = shutil.which("mise") or shutil.which(str(Path.home() / ".local/bin/mise"))
        if mise:
            step("Ferramentas globais do mise", "update-mise", [mise, "upgrade", "--global", "--yes"])
        else:
            print_status("\nmise ignorado · não instalado.", WARNING)

        print_status("\nTemas MyArch", ACCENT)
        try:
            update_themes()
        except (OSError, ValueError) as error:
            failures.append("Temas MyArch")
            print_status(str(error), ERROR, sys.stderr)

        if failures:
            raise RequestError("\nFalha ao atualizar: " + ", ".join(failures))
        print_status("\nAtualização concluída", SUCCESS)


def terminal_geometry(monitor):
    result = subprocess.run([HYPRCTL, "-j", "monitors"], check=True, capture_output=True, text=True, timeout=5)
    outputs = json.loads(result.stdout)
    output = monitor_for(outputs, monitor)
    if output is None:
        raise RequestError("Nenhuma tela disponível para o terminal de pacotes.")
    usable_width, usable_height = usable_size(output, symmetric=True)
    if min(usable_width, usable_height) < 80:
        raise RequestError("A área disponível é pequena demais para o terminal de pacotes.")
    return (min(900, usable_width, max(520, round(usable_width * 0.53))),
            min(480, usable_height, max(300, round(usable_height * 0.5))), output["name"])


def launch(source, review, targets, monitor, *, removing=False):
    if removing:
        validate_removal(source, targets)
    else:
        targets_for(source, targets)
    if (removing or review is not None) and not re.fullmatch(r"[a-f0-9]{64}", review or ""):
        raise RequestError("Revise o plano antes de continuar.")
    action = "remove" if removing else "install"
    arguments = ["install-curated", *targets] if review is None else [action, source, review, *targets]
    title = "Remover pacotes · MyArch" if removing else "Instalador MyArch"
    return launch_terminal(monitor, title, arguments)


def launch_terminal(monitor, title, arguments):
    if not shutil.which(TERMINAL):
        raise RequestError("O terminal Foot não está disponível.")
    width, height, monitor = terminal_geometry(monitor)
    command = ["exec", TERMINAL, "--app-id=org.myarch.packages", f"--title={title}",
               "/usr/bin/python3", str(Path(__file__).resolve()), *arguments]
    shell_command = shlex.join(command)
    if any(ord(char) < 32 for char in shell_command + monitor):
        raise RequestError("Argumentos inválidos para abrir o terminal.")
    rules = f"float = true, center = true, size = {{{width}, {height}}}"
    if monitor:
        rules += ", monitor = " + json.dumps(monitor, ensure_ascii=False)
    expression = f"hl.dsp.exec_cmd({json.dumps(shell_command, ensure_ascii=False)}, {{{rules}}})"
    result = subprocess.run([HYPRCTL, "dispatch", expression], check=False, capture_output=True,
                            text=True, timeout=5)
    if result.returncode or result.stdout.strip() != "ok":
        raise RequestError(result.stderr.strip() or result.stdout.strip()
                           or "Não foi possível abrir o terminal de pacotes.")
    return {"started": True}


def dispatch(args):
    match args.action:
        case "launch-update":
            return launch_terminal(args.monitor, "Atualizar · MyArch", ["update"])
        case "update":
            return update()
        case "catalog":
            return official_catalog()
        case "installed-catalog":
            return installed_catalog()
        case "installed-details":
            return installed_details(args.value)
        case "refresh-aur":
            return aur_catalog.refresh(AUR)
        case "flatpak-catalog":
            return flatpak_backend.catalog()
        case "installed-flatpaks":
            return flatpak_backend.removal_catalog()
        case "installed-flatpak-details":
            return flatpak_backend.removal_details(args.value)
        case "refresh-flatpak":
            return flatpak_backend.refresh()
        case "setup-flatpak":
            return flatpak_backend.setup()
        case "flatpak-details":
            return flatpak_backend.details(args.value)
        case "search":
            return aur_search(args.value)
        case "details":
            return aur_details(args.value) if args.value.startswith("aur/") else official_details(args.value)
        case "recipe":
            return recipe(args.value)
        case "plan":
            return installation_plan(args.source, args.targets)
        case "launch":
            return launch(args.source, args.review, args.targets, args.monitor)
        case "install":
            return install(args.source, args.review, args.targets)
        case "plan-remove":
            return removal_plan(args.source, args.targets)
        case "launch-remove":
            return launch(args.source, args.review, args.targets, args.monitor, removing=True)
        case "remove":
            return remove(args.source, args.review, args.targets)
        case "launch-curated" | "install-curated":
            source = "aur" if args.target.startswith("aur/") else "official"
            if args.action == "launch-curated":
                return launch(source, None, [args.target], args.monitor)
            return install(source, None, [args.target])


def wait_for_close():
    if not sys.stdin.isatty() or not sys.stdout.isatty():
        return
    fd = sys.stdin.fileno()
    try:
        original = termios.tcgetattr(fd)
        tty.setcbreak(fd)
        try:
            print_status("\nPressione qualquer tecla para fechar…", CUE)
            os.read(fd, 1)
        finally:
            termios.tcsetattr(fd, termios.TCSAFLUSH, original)
    except (KeyboardInterrupt, OSError, termios.error):
        # A closed terminal can disappear while waiting or restoring its settings.
        pass


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    for action in ("catalog", "installed-catalog", "refresh-aur", "flatpak-catalog", "installed-flatpaks",
                   "refresh-flatpak", "setup-flatpak"):
        commands.add_parser(action)
    for action in ("search", "details", "recipe", "flatpak-details", "installed-details", "installed-flatpak-details"):
        commands.add_parser(action).add_argument("value")
    removal_actions = {"plan-remove", "launch-remove", "remove"}
    for action in ("plan", "launch", "install", "plan-remove", "launch-remove", "remove"):
        subparser = commands.add_parser(action)
        if action in {"launch", "launch-remove"}:
            subparser.add_argument("--monitor", default="")
        sources = ["arch", "flatpak"] if action in removal_actions else ["official", "aur", "flatpak"]
        subparser.add_argument("source", choices=sources)
        if action not in {"plan", "plan-remove"}:
            subparser.add_argument("review")
        subparser.add_argument("targets", nargs="+")
    for action in ("launch-curated", "install-curated"):
        subparser = commands.add_parser(action)
        if action == "launch-curated":
            subparser.add_argument("--monitor", default="")
        subparser.add_argument("target")
    commands.add_parser("launch-update").add_argument("--monitor", default="")
    commands.add_parser("update")
    args = parser.parse_args()
    in_terminal = args.action in {"install", "install-curated", "remove", "update"}
    status = 0
    try:
        data = dispatch(args)
        if not in_terminal:
            print(json.dumps(data, ensure_ascii=False))
    except (RequestError, flatpak_backend.FlatpakError, OSError, URLError, KeyError, ValueError, TypeError, EOFError,
            sqlite3.Error, subprocess.SubprocessError) as error:
        message = str(error) or type(error).__name__
        if args.action in {"search", "details", "recipe", "refresh-aur"} and isinstance(error, (URLError, TimeoutError)):
            message = "Não foi possível acessar o AUR. Tente novamente."
        elif args.action == "refresh-aur":
            message = "Não foi possível preparar o catálogo do AUR. Tente novamente."
        if in_terminal:
            print_status(message, ERROR, sys.stderr)
        else:
            print(message, file=sys.stderr, flush=True)
        status = 1
    except KeyboardInterrupt:
        status = 130
        if in_terminal:
            operation = {"remove": "Remoção", "update": "Atualização"}.get(args.action, "Instalação")
            print_status(f"\n{operation} interrompida.", WARNING, sys.stderr)
    if in_terminal:
        wait_for_close()
    return status


if __name__ == "__main__":
    sys.exit(main())
