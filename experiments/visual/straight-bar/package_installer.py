"""Query Arch packages and hand confirmed requests to an interactive terminal."""

import argparse
import fcntl
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import UTC, datetime
from pathlib import Path
from urllib.error import URLError
from urllib.parse import quote, urlencode
from urllib.request import Request, urlopen

PACMAN = "/usr/bin/pacman"
YAY = "/usr/bin/yay"
SUDO = "/usr/bin/sudo"
TERMINAL = "/usr/bin/xdg-terminal-exec"
AUR = "https://aur.archlinux.org"
IDENTIFIER = re.compile(r"[a-zA-Z0-9_@+.][a-zA-Z0-9_@+.-]*\Z")
DEPENDENCY_NAME = re.compile(r"^[^<>=]+")
MAX_TARGETS = 64


class RequestError(Exception):
    pass


def identifier(name):
    if not IDENTIFIER.fullmatch(name) or name in {".", ".."}:
        raise RequestError("Identificador de pacote ou repositório inválido.")
    return name


def targets_for(source, targets):
    if not 1 <= len(targets) <= MAX_TARGETS or len(set(targets)) != len(targets):
        raise RequestError(f"Marque de 1 a {MAX_TARGETS} pacotes distintos.")
    for target in targets:
        repo, slash, name = target.partition("/")
        if not slash or (source == "aur") != (repo == "aur"):
            raise RequestError("Origem do pacote incompatível.")
        identifier(repo)
        identifier(name)
    return targets


def pacman(*args, accepted=(0,)):
    result = subprocess.run([PACMAN, *args], check=False, capture_output=True, text=True,
                            encoding="utf-8", errors="replace", timeout=15,
                            env=dict(os.environ, LC_ALL="C"))
    if result.returncode not in accepted or (result.returncode == 1 and result.stderr.strip()):
        raise RequestError(result.stderr.strip() or "A consulta ao pacman falhou.")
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
        raise RequestError("A consulta ao AUR falhou: " + payload.get("error", ""))
    return payload["results"]


def aur_search(query):
    query = query.strip()
    if len(query) < 2:
        return []
    if len(query) > 120:
        raise RequestError("A busca no AUR aceita até 120 caracteres.")
    rows = aur_rpc("search/" + quote(query, safe="") + "?by=name-desc")
    installed = installed_versions()
    rows.sort(key=lambda row: (not row["Name"].startswith(query.lower()), row["Name"]))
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
    info = aur_info([name]).get(name)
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
    if source == "aur":
        names = [target.split("/")[1] for target in targets]
        available = aur_info(names)
        if any(name not in available for name in names):
            raise RequestError("A seleção contém pacotes que saíram do AUR.")
        rows = [{"repository": "aur", "name": name, "version": available[name]["Version"],
                 "modified": available[name]["LastModified"]} for name in names]
        notes = ""
    else:
        # Reject group names and implicit providers as direct user selections.
        info, _ = pacman("-Si", "--", *targets)
        selected = {f"{fields.get('Repository')}/{fields.get('Name')}"
                    for block in info.strip().split("\n\n") if (fields := info_fields(block))}
        if selected != set(targets):
            raise RequestError("O catálogo mudou. Reabra o instalador e revise a seleção.")
        output, notes = pacman("-Sp", "--needed", "--noconfirm",
                               "--print-format", "%r %n %v %s", "--", *targets)
        rows = []
        for line in output.splitlines():
            repo, name, version, size = line.split()
            rows.append({"repository": repo, "name": name, "version": version, "download": int(size)})
    signature = hashlib.sha256(json.dumps(rows, sort_keys=True).encode()).hexdigest()
    return {"rows": rows, "notes": notes.strip(), "review": signature,
            "canLaunch": bool(rows) and bool(shutil.which(TERMINAL))
            and bool(shutil.which(YAY if source == "aur" else SUDO))}


def install_interactively(source, review, targets):
    if os.geteuid() == 0 or not sys.stdin.isatty():
        raise RequestError("Abra a instalação em um terminal na sua conta de usuário.")
    lock = Path(os.environ["XDG_RUNTIME_DIR"]) / "myarch-package-installer.lock"
    fd = os.open(lock, os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW | os.O_CLOEXEC, 0o600)
    with os.fdopen(fd, "r+") as stream:
        try:
            fcntl.flock(stream, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError as error:
            raise RequestError("Já há uma instalação do MyArch em andamento.") from error
        plan = installation_plan(source, targets)
        if plan["review"] != review or not plan["canLaunch"]:
            raise RequestError("O plano mudou ou ficou indisponível. Revise a seleção no MyArch.")
        if source == "aur":
            print("Revise os PKGBUILDs, as dependências e os conflitos no yay antes de confirmar.", flush=True)
            command = [YAY, "-S", "--needed", "--confirm", "--diffmenu", "--noanswerdiff",
                       "--editmenu", "--noansweredit",
                       "--aururl", AUR, "--aurrpcurl", AUR + "/rpc", "--", *targets]
        else:
            command = [SUDO, "--", PACMAN, "-S", "--needed", "--", *targets]
        result = subprocess.run(command, check=False)
        if result.returncode:
            raise RequestError(f"A instalação foi interrompida ou falhou (status {result.returncode}).")
        versions = installed_versions()
        missing = [target for target in targets if target.split("/")[1] not in versions]
        if missing:
            raise RequestError("Pacotes não encontrados após a instalação: " + ", ".join(missing))
        print("Pacotes presentes após a operação:", flush=True)
        for target in targets:
            name = target.split("/")[1]
            print(f"  {name} {versions[name]}", flush=True)


def launch(source, review, targets):
    targets_for(source, targets)
    if not re.fullmatch(r"[a-f0-9]{64}", review):
        raise RequestError("Revise o plano antes de instalar.")
    command = [TERMINAL, "/usr/bin/python3", str(Path(__file__).resolve()), "install",
               source, review, *targets]
    with tempfile.TemporaryFile() as errors:
        terminal = subprocess.Popen(command, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                                    stderr=errors, start_new_session=True)
        try:
            result = terminal.wait(timeout=0.25)
        except subprocess.TimeoutExpired:
            return {"started": True}
        if result:
            errors.seek(0)
            message = errors.read(4096).decode(errors="replace").strip()
            raise RequestError(message or "Não foi possível abrir o terminal.")
    return {"started": True}


def dispatch(args):
    match args.action:
        case "catalog":
            return official_catalog()
        case "search":
            return aur_search(args.value)
        case "details":
            return aur_details(args.value) if args.value.startswith("aur/") else official_details(args.value)
        case "recipe":
            return recipe(args.value)
        case "plan":
            return installation_plan(args.source, args.targets)
        case "launch":
            return launch(args.source, args.review, args.targets)
        case "install":
            return install_interactively(args.source, args.review, args.targets)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    commands.add_parser("catalog")
    for action in ("search", "details", "recipe"):
        commands.add_parser(action).add_argument("value")
    for action in ("plan", "launch", "install"):
        subparser = commands.add_parser(action)
        subparser.add_argument("source", choices=["official", "aur"])
        if action != "plan":
            subparser.add_argument("review")
        subparser.add_argument("targets", nargs="+")
    args = parser.parse_args()
    try:
        data = dispatch(args)
        if args.action != "install":
            print(json.dumps(data, ensure_ascii=False))
        return 0
    except (RequestError, OSError, URLError, KeyError, ValueError, subprocess.SubprocessError) as error:
        print(str(error) or type(error).__name__, file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        return 130
    finally:
        if args.action == "install" and sys.stdin.isatty() and os.geteuid() != 0:
            try:
                input("\nPressione Enter para fechar. ")
            except (EOFError, KeyboardInterrupt):
                pass


if __name__ == "__main__":
    sys.exit(main())
