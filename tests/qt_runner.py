"""Run the isolated Qt suites and retain output on failures and timeouts."""

from pathlib import Path
import subprocess
from typing import Mapping

RUNNER = Path("/usr/lib/qt6/bin/qmltestrunner")


def run_qt_tests(
    command: list[str],
    *,
    env: Mapping[str, str],
    timeout: float,
    heading: str,
    cwd: Path | None = None,
) -> subprocess.CompletedProcess[str]:
    try:
        result = subprocess.run(
            command,
            cwd=cwd,
            env=env,
            text=True,
            encoding="utf-8",
            errors="replace",
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
        )
    except subprocess.TimeoutExpired as error:
        partial = error.stdout or ""
        if isinstance(partial, bytes):
            partial = partial.decode("utf-8", errors="replace")
        print(f"\n{heading} before timeout\n{partial}", flush=True)
        raise AssertionError(f"{heading} timed out after {timeout:g} seconds") from error

    print(f"\n{heading}\n{result.stdout}", flush=True)
    return result
