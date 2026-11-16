"""Read-only MCP smoke test; run with the documented isolated venv Python."""
import json
import os
from pathlib import Path
import tempfile

import anyio
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

ROOT = Path(__file__).resolve().parents[1]
SERVER = Path.home() / '.cache/myarchlinux/quickshell-mcp-2.17.0/bin/quickshell-mcp'

async def main():
    if not SERVER.is_file():
        raise SystemExit('Pinned MCP virtual environment missing; see docs.')
    with tempfile.TemporaryDirectory(prefix='myarch-mcp-') as tmp:
        os.chmod(tmp, 0o700)
        env = {'PATH': '/usr/bin:/bin', 'HOME': tmp, 'LANG': 'C.UTF-8',
               'XDG_CACHE_HOME': tmp + '/cache', 'XDG_CONFIG_HOME': tmp + '/config',
               'XDG_RUNTIME_DIR': tmp}
        params = StdioServerParameters(command=str(SERVER), args=[], env=env, cwd=str(ROOT))
        async with stdio_client(params) as (read, write):
            async with ClientSession(read, write) as session:
                info = await session.initialize()
                print('Connected:', info.serverInfo.name, 'protocol-reported version:', info.serverInfo.version)
                names = {t.name for t in (await session.list_tools()).tools}
                calls = [
                    ('quickshell_list_versions', {}),
                    ('quickshell_get_type', {'type_name': 'PanelWindow', 'version': '0.3.2'}),
                    ('quickshell_check_compatibility', {'type': 'PanelWindow', 'version': '0.3.2'}),
                    ('quickshell_validate_qml', {'source': (ROOT / 'experiments/visual/adapted/IslandBackground.qml').read_text(), 'filename': 'IslandBackground.qml', 'version': '0.3.2'}),
                ]
                for name, args in calls:
                    if name not in names:
                        raise RuntimeError('Missing tool: ' + name)
                    with anyio.fail_after(60):
                        result = await session.call_tool(name, args)
                    if result.isError or not result.content:
                        raise RuntimeError('MCP error: ' + name)
                    raw = result.content[0].text
                    if name == 'quickshell_check_compatibility':
                        print(name, json.loads(raw).get('compatibility'))
                    elif name == 'quickshell_validate_qml':
                        diagnostics = json.loads(raw).get('diagnostics', [])
                        print(name, 'diagnostics:', len(diagnostics), '(manual review required)')
                    else:
                        print(name, 'returned', len(raw), 'characters')

if __name__ == '__main__':
    anyio.run(main)
