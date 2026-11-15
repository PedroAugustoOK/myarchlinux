#!/usr/bin/env python3
"""Read-only source path contract and temporary cp -a fixture; no live installer."""
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(os.environ.get('MINFLAIR_AUDIT_SOURCE', Path.home() / '.minflair'))
BINARY = Path(os.environ.get('MINFLAIR_AUDIT_BINARY', ROOT / 'target/release/minflair'))

class Contracts(unittest.TestCase):
    def test_xdg_preference_paths(self):
        if not BINARY.is_file() or not (ROOT / 'config/quickshell/Scripts/minflair_components.py').is_file():
            self.skipTest('provide MINFLAIR_AUDIT_SOURCE and MINFLAIR_AUDIT_BINARY')
        with tempfile.TemporaryDirectory(prefix='myarch-xdg-') as temp:
            home = Path(temp) / 'home'; home.mkdir()
            xdg = Path(temp) / 'xdg'
            env = {'HOME': str(home), 'XDG_CONFIG_HOME': str(xdg), 'PATH': '/usr/bin:/bin', 'PYTHONDONTWRITEBYTECODE': '1', 'LANG': 'C'}
            out = subprocess.check_output([str(BINARY), 'components', '--repo', str(ROOT), 'list', '--json'], env=env, text=True)
            cli_path = Path(json.loads(out)['preferences'])
            script = ROOT / 'config/quickshell/Scripts/minflair_components.py'
            helper_path = subprocess.check_output(['/usr/bin/python3', '-c', 'import sys; sys.path.insert(0,sys.argv[1]); import minflair_components as m; print(m.preferences_path())', str(script.parent)], env=env, text=True).strip()
            self.assertEqual(cli_path, xdg / 'minflair/preferences.conf')
            self.assertEqual(Path(helper_path), home / '.config/minflair/preferences.conf')
            self.assertNotEqual(str(cli_path), helper_path)
            self.assertFalse(xdg.exists())

    def test_pull_dry_run_changes_isolated_checkout(self):
        if not BINARY.is_file():
            self.skipTest('provide MINFLAIR_AUDIT_BINARY')
        with tempfile.TemporaryDirectory(prefix='myarch-pull-') as temp:
            root = Path(temp); home = root / 'home'; home.mkdir()
            env = {'HOME': str(home), 'XDG_CONFIG_HOME': str(home / 'config'),
                   'XDG_DATA_HOME': str(home / 'data'), 'PATH': '/usr/bin:/bin',
                   'GIT_CONFIG_NOSYSTEM': '1', 'GIT_CONFIG_GLOBAL': '/dev/null',
                   'GIT_TERMINAL_PROMPT': '0', 'GIT_ALLOW_PROTOCOL': 'file', 'LANG': 'C'}
            def git(*args, cwd=None):
                return subprocess.run(['git', *map(str, args)], cwd=cwd, env=env,
                                      stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                      text=True, check=True).stdout.strip()
            remote=root/'remote.git'; seed=root/'seed'; work=root/'work'
            git('init','--bare','--initial-branch=main',remote)
            git('init','--initial-branch=main',seed)
            git('config','user.name','Fixture',cwd=seed)
            git('config','user.email','fixture@example.invalid',cwd=seed)
            manifest=seed/'config/quickshell/components.tsv'; manifest.parent.mkdir(parents=True)
            manifest.write_text('fixture\n')
            git('add','.',cwd=seed); git('commit','-m','initial',cwd=seed)
            git('remote','add','origin',remote,cwd=seed); git('push','-u','origin','main',cwd=seed)
            git('clone',remote,work)
            (seed/'marker').write_text('changed\n')
            git('add','.',cwd=seed); git('commit','-m','next',cwd=seed); git('push',cwd=seed)
            before=git('rev-parse','HEAD',cwd=work)
            result=subprocess.run([str(BINARY),'update','--repo',str(work),'--pull','--dry-run','--no-input'],
                                  cwd=root,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
            self.assertNotEqual(result.returncode,0)
            self.assertIn('packages.txt not found',result.stdout)
            self.assertNotEqual(before,git('rev-parse','HEAD',cwd=work))
            self.assertTrue((work/'marker').is_file())
            self.assertFalse((home/'.config/quickshell').exists())

    def test_cp_archive_merge_and_restore_fixture(self):
        with tempfile.TemporaryDirectory(prefix='myarch-backup-') as temp:
            root=Path(temp); home=root/'home'; src=root/'source'; backup=root/'backup'; home.mkdir(); src.mkdir(); backup.mkdir()
            dest=home/'config'; dest.mkdir(); (dest/'changed').write_text('old'); (dest/'user-only').write_text('retained'); (dest/'changed').chmod(0o640); (dest/'link').symlink_to('changed')
            subprocess.run(['cp','-a',str(dest),str(backup/'config')],check=True)
            new=src/'config'; new.mkdir(); (new/'changed').write_text('new'); (new/'new-only').write_text('new')
            subprocess.run(['cp','-a',str(new),str(home)],check=True)
            self.assertEqual((dest/'changed').read_text(),'new'); self.assertEqual((dest/'user-only').read_text(),'retained')
            subprocess.run(['cp','-a',str(backup/'config')+'/.',str(dest)],check=True)
            self.assertEqual((dest/'changed').read_text(),'old'); self.assertEqual((dest/'changed').stat().st_mode & 0o777,0o640)
            self.assertTrue((dest/'link').is_symlink()); self.assertTrue((dest/'new-only').exists())

if __name__ == '__main__': unittest.main()
