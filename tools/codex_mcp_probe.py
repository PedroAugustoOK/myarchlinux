"""Check Codex's Quickshell MCP allowlist and exercise two read-only tools."""
import argparse
import asyncio
import json
import os
from pathlib import Path
import shutil
import tempfile
import tomllib

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / '.codex/config.toml'

async def main(project_profile):
    codex = shutil.which('codex')
    if not codex:
        raise SystemExit('Codex CLI not found')
    allowed = set(tomllib.loads(CONFIG.read_text())['mcp_servers']['quickshell']['enabled_tools'])
    with tempfile.TemporaryDirectory(prefix='myarch-codex-mcp-') as tmp:
        if project_profile:
            work = ROOT
            env = os.environ.copy()
        else:
            base = Path(tmp)
            work = base / 'work'
            (work / '.codex').mkdir(parents=True)
            shutil.copyfile(CONFIG, work / '.codex/config.toml')
            home = base / 'codex'
            home.mkdir()
            (home / 'config.toml').write_text(
                '[projects.' + json.dumps(str(work)) + ']\ntrust_level = "trusted"\n'
            )
            env = {'HOME': str(Path.home()), 'PATH': '/usr/bin:/bin', 'CODEX_HOME': str(home), 'LANG': 'C.UTF-8'}
        proc = await asyncio.create_subprocess_exec(
            codex, 'app-server', '--listen', 'stdio://',
            cwd=work, env=env, stdin=asyncio.subprocess.PIPE,
            stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.DEVNULL,
            limit=4 * 1024 * 1024,
        )
        async def call(num, method, params):
            proc.stdin.write((json.dumps({'id': num, 'method': method, 'params': params}) + '\n').encode())
            await proc.stdin.drain()
            while True:
                line = await asyncio.wait_for(proc.stdout.readline(), 60)
                if not line:
                    raise RuntimeError('Codex app-server closed')
                message = json.loads(line)
                if message.get('id') == num:
                    if 'error' in message:
                        raise RuntimeError(f'{method}: {message["error"]}')
                    return message['result']
        try:
            await call(1, 'initialize', {'clientInfo': {'name': 'myarch-audit', 'version': '1'}, 'capabilities': {}})
            proc.stdin.write(b'{"method":"initialized","params":{}}\n'); await proc.stdin.drain()
            thread = await call(2, 'thread/start', {'cwd': str(work), 'ephemeral': True})
            tid = thread['thread']['id']
            for attempt in range(30):
                status = await call(3 + attempt, 'mcpServerStatus/list', {'threadId': tid})
                server = next((e for e in status['data'] if e['name'] == 'quickshell'), None)
                if server is not None and server['runtimeStatus'] != 'starting':
                    break
                await asyncio.sleep(0.5)
            if server is None:
                raise RuntimeError('Codex did not load the project Quickshell MCP configuration')
            exposed = set(server['tools'])
            if server['runtimeStatus'] != 'connected' or exposed != allowed:
                raise RuntimeError(f'Unexpected state or tools: {server["runtimeStatus"]}: {sorted(exposed)}')
            print('Codex connected; exactly', len(exposed), 'allowed tools:', ', '.join(sorted(exposed)))
            result = await call(100, 'mcpServer/tool/call', {'threadId': tid, 'server': 'quickshell', 'tool': 'quickshell_get_type', 'arguments': {'type_name': 'PanelWindow', 'version': '0.3.2'}})
            if result.get('isError') or not any('PanelWindow' in c.get('text', '') for c in result.get('content', [])):
                raise RuntimeError('PanelWindow lookup failed')
            print('Codex MCP PanelWindow documentation call succeeded')
            result = await call(101, 'mcpServer/tool/call', {'threadId': tid, 'server': 'quickshell', 'tool': 'quickshell_validate_qml', 'arguments': {'source': 'import QtQuick\nItem { width: 10; height: 10 }', 'version': '0.3.2', 'filename': 'synthetic.qml'}})
            if result.get('isError') or not result.get('content'):
                raise RuntimeError('Synthetic QML validation call failed')
            print('Codex MCP synthetic QML validation call succeeded; diagnostics require review')
        finally:
            proc.terminate()
            try:
                await asyncio.wait_for(proc.wait(), 5)
            except TimeoutError:
                proc.kill(); await proc.wait()

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        '--project-profile', action='store_true',
        help='Use the current Codex profile and this checkout for a fresh ephemeral thread.',
    )
    asyncio.run(main(parser.parse_args().project_profile))
