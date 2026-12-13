#!/usr/bin/env python3
"""Persist bounded notification history and quiet mode in a private state file."""
import json
import math
import os
from pathlib import Path
import re
import sys
import tempfile
import time

MAX_ENTRIES = 100
MAX_AGE = 24 * 60 * 60
CODE_CONTEXT = re.compile(r'\b(code|otp|verification|verify|pin|2fa|código|codigo|verificação|verificacao|senha)\b', re.I)
CODE_VALUE = re.compile(r'(?<!\d)\d{4,10}(?!\d)')


def sanitize_entries(items, now):
    result = []
    for item in items[:MAX_ENTRIES]:
        if not isinstance(item, dict):
            continue
        timestamp = item.get('timestamp')
        if not isinstance(timestamp, (float, int)) or isinstance(timestamp, bool) or not math.isfinite(timestamp) or timestamp > now + 60 or now - timestamp > MAX_AGE:
            continue
        title = str(item.get('title', ''))[:512]
        message = str(item.get('message', ''))[:4096]
        if CODE_CONTEXT.search(title + ' ' + message) and CODE_VALUE.search(title + ' ' + message):
            title, message = 'Notificação sensível', 'Conteúdo oculto no histórico'
        progress = item.get('progress', -1)
        if not isinstance(progress, (int, float)) or isinstance(progress, bool) or not math.isfinite(progress):
            progress = -1
        result.append({'id': str(item.get('id', ''))[:80], 'title': title, 'message': message,
                       'appName': str(item.get('appName', ''))[:256],
                       'origin': str(item.get('origin', ''))[:256],
                       'appIcon': str(item.get('appIcon', ''))[:256],
                       'critical': item.get('critical') is True,
                       'timestamp': timestamp, 'progress': progress})
    return result


def sanitize(state, now=None):
    now = time.time() if now is None else now
    if (not isinstance(state, dict) or not isinstance(state.get('quiet'), bool) or
            not isinstance(state.get('history'), list) or not isinstance(state.get('live', []), list)):
        raise ValueError('Invalid notification state')
    return {'quiet': state['quiet'], 'history': sanitize_entries(state['history'], now),
            'live': sanitize_entries(state.get('live', []), now)}


def state_path():
    base = Path(os.environ.get('XDG_STATE_HOME') or Path.home() / '.local/state')
    directory = base / 'myarchlinux' / 'notifications'
    directory.mkdir(parents=True, mode=0o700, exist_ok=True)
    if directory.is_symlink() or not directory.is_dir():
        raise OSError('Invalid notification state directory')
    os.chmod(directory, 0o700)
    return directory / 'state.json'


def load(path):
    if not path.exists():
        return {'quiet': False, 'history': [], 'live': []}
    if path.is_symlink() or not path.is_file() or path.stat().st_size > 1024 * 1024:
        raise OSError('Invalid notification state file')
    with path.open(encoding='utf-8') as handle:
        return sanitize(json.load(handle))


def save(path, state):
    clean = sanitize(state)
    fd, tmp = tempfile.mkstemp(prefix='.notifications-', dir=path.parent)
    try:
        os.fchmod(fd, 0o600)
        with os.fdopen(fd, 'w', encoding='utf-8') as handle:
            json.dump(clean, handle, ensure_ascii=False, separators=(',', ':'))
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


def main():
    try:
        path = state_path()
        data = load(path)
        print(json.dumps({'type': 'ready', **data}, ensure_ascii=False), flush=True)
    except (OSError, ValueError, json.JSONDecodeError):
        print('{"type":"error"}', flush=True)
        return 1
    for line in sys.stdin:
        try:
            if len(line) > 1024 * 1024:
                raise ValueError('Notification state too large')
            message = json.loads(line)
            if message.get('type') == 'save':
                save(path, message)
        except (OSError, ValueError, TypeError, json.JSONDecodeError):
            print('{"type":"error"}', flush=True)
            return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
