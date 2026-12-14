"""Cache the public AUR archive for package searches and details."""

import fcntl
import gzip
import json
import os
import sqlite3
import tempfile
import time
import zlib
from contextlib import closing
from pathlib import Path
from urllib.request import Request, urlopen

FRESH_SECONDS = 6 * 60 * 60
RESULT_LIMIT = 250
MAX_LINE = 512 * 1024
MAX_ARCHIVE = 192 * 1024 * 1024
MAX_PACKAGES = 250_000


def cache_path():
    cache_home = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
    return cache_home / "myarchlinux" / "packages" / "aur-v1.sqlite"


def read_only(path):
    return sqlite3.connect(path.absolute().as_uri() + "?mode=ro", uri=True)


def search(term):
    try:
        with closing(read_only(cache_path())) as database:
            rows = database.execute("""
                SELECT name, version, description FROM (
                    SELECT name, version, description, popularity,
                           CASE WHEN lower(name) = :term THEN 0
                                WHEN instr(lower(name), :term) = 1 THEN 1
                                WHEN instr(lower(name), :term) > 0 THEN 2
                                WHEN instr(description_key, :term) > 0 THEN 3 END AS rank
                    FROM packages
                ) WHERE rank IS NOT NULL
                ORDER BY rank, popularity DESC, name
                LIMIT :limit
                """, {"term": term.casefold(), "limit": RESULT_LIMIT}).fetchall()
    except sqlite3.Error:
        return None
    return [{"Name": name, "Version": version, "Description": description}
            for name, version, description in rows]


def details(name):
    try:
        with closing(read_only(cache_path())) as database:
            row = database.execute("SELECT payload FROM details WHERE name = ?", (name,)).fetchone()
        return json.loads(zlib.decompress(row[0])) if row else None
    except (sqlite3.Error, zlib.error, ValueError, TypeError):
        return None


def revision(path):
    try:
        with closing(read_only(path)) as database:
            if not database.execute("SELECT 1 FROM packages LIMIT 1").fetchone():
                return ""
            return str(path.stat().st_mtime_ns)
    except (OSError, sqlite3.Error):
        return ""


def archive_entries(stream):
    # Aurweb emits its metadata array with one JSON object per line.
    if stream.readline(MAX_LINE).strip() != b"[":
        raise ValueError("Formato inesperado no catálogo do AUR.")
    total = 0
    for _ in range(MAX_PACKAGES + 1):
        line = stream.readline(MAX_LINE)
        total += len(line)
        if line.strip() == b"]":
            if stream.read(1):
                raise ValueError("Dados extras no catálogo do AUR.")
            return
        if not line or len(line) == MAX_LINE or total > MAX_ARCHIVE:
            break
        item = json.loads(line.rstrip().removesuffix(b","))
        if (not isinstance(item, dict) or not isinstance(item.get("Name"), str)
                or not isinstance(item.get("Version"), str)):
            raise TypeError("Entrada inválida no catálogo do AUR.")
        yield item
    raise ValueError("Catálogo do AUR incompleto ou excedeu o limite de leitura.")


def import_archive(database, stream):
    database.executescript("""
        CREATE TABLE packages (
            name TEXT PRIMARY KEY, version TEXT NOT NULL, description TEXT NOT NULL,
            description_key TEXT NOT NULL, popularity REAL NOT NULL
        );
        CREATE TABLE details (name TEXT PRIMARY KEY, payload BLOB NOT NULL);
        """)
    for item in archive_entries(stream):
        name = item["Name"]
        description = item.get("Description") or ""
        database.execute("INSERT INTO packages VALUES (?, ?, ?, ?, ?)",
                         (name, item["Version"], description, description.casefold(), item.get("Popularity") or 0))
        payload = json.dumps(item, separators=(",", ":"), ensure_ascii=False).encode()
        database.execute("INSERT INTO details VALUES (?, ?)", (name, zlib.compress(payload, level=1)))
    if not database.execute("SELECT 1 FROM packages LIMIT 1").fetchone():
        raise ValueError("O catálogo do AUR está vazio.")


def refresh(origin):
    path = cache_path()
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with path.with_suffix(".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        current = revision(path)
        if current and time.time_ns() - int(current) < FRESH_SECONDS * 1_000_000_000:
            return {"revision": current}

        fd, filename = tempfile.mkstemp(dir=path.parent, prefix="aur-v1-")
        os.close(fd)
        staged = Path(filename)
        try:
            request = Request(origin + "/packages-meta-ext-v1.json.gz",
                              headers={"User-Agent": "MyArch-Package-Installer/1.0"})
            with (urlopen(request, timeout=8) as response,
                  gzip.GzipFile(fileobj=response) as stream,
                  closing(sqlite3.connect(staged)) as database,
                  database):
                import_archive(database, stream)
            os.replace(staged, path)
        except (OSError, EOFError, ValueError, TypeError, sqlite3.Error, zlib.error):
            if not current:
                raise
            return {"revision": current, "stale": True}
        finally:
            staged.unlink(missing_ok=True)
        return {"revision": revision(path)}
