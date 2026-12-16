"""Exercise the genuine greetd IPC, PAM and Secret Service in the guest."""

import json
import os
from pathlib import Path
import pwd
import secrets
import socket
import struct
import subprocess
import sys
import time


STATE = Path('/run/myarch-keyring')
ACCOUNT = 'myarch-test'
LOGIN = '/org/freedesktop/secrets/collection/login'
SERVICE = 'org.freedesktop.secrets'
AUTH_MODULE = Path('/usr/lib/security/pam_gnome_keyring.so')


def command(*args, data=None):
    result = subprocess.run(args, input=data, text=True, capture_output=True, timeout=35)
    if result.returncode:
        raise RuntimeError(f'{args[0]} failed: {result.stderr.strip()}')
    return result.stdout.strip()


def require(condition, description):
    if not condition:
        raise RuntimeError(description)


def exchange(connection, **request):
    message = json.dumps(request).encode()
    connection.write(struct.pack('=I', len(message)) + message)
    connection.flush()
    length, = struct.unpack('=I', connection.read(4))
    require(length <= 65536, 'Unexpected greetd response length')
    return json.loads(connection.read(length))


def authenticate(connection, password):
    reply = exchange(connection, type='create_session', username=ACCOUNT)
    answered = 0
    while reply['type'] == 'auth_message':
        prompt = reply['auth_message_type']
        require(prompt in ('secret', 'info', 'error'), 'Unexpected PAM prompt')
        answered += prompt == 'secret'
        require(answered <= 1, 'Unexpected extra password prompt')
        reply = exchange(connection, type='post_auth_message_response',
                         response=password if prompt == 'secret' else None)
    require(answered == 1, 'PAM did not ask for the account password')
    return reply


def greeter():
    phase = (STATE / 'phase').read_text()
    running = STATE / 'greeter' / phase
    if running.exists():
        (STATE / 'greeter' / (phase + '-returned')).touch()
        time.sleep(60)
        return
    running.touch()
    password = (STATE / 'password').read_text()
    with socket.socket(socket.AF_UNIX) as sock:
        sock.settimeout(20)
        sock.connect(os.environ['GREETD_SOCK'])
        with sock.makefile('rwb') as connection:
            if phase == 'reject':
                result = authenticate(connection, secrets.token_hex(24))
                require(result.get('error_type') == 'auth_error', 'Wrong password was not rejected')
                (STATE / 'greeter' / 'rejected').touch()
                time.sleep(60)
                return
            require(authenticate(connection, password)['type'] == 'success', 'Password login failed')
            result = exchange(connection, type='start_session',
                              cmd=['/usr/bin/python', __file__, 'session', phase], env=[])
            require(result['type'] == 'success', 'greetd could not start the session')


def session(phase):
    status = STATE / 'session' / phase
    require(pwd.getpwuid(os.getuid()).pw_name == ACCOUNT, 'Unexpected account in session')
    if phase == 'console':
        status.write_text('login without the optional module')
        return
    marker = (STATE / 'marker').read_text()
    bus = ['busctl', '--user', '--timeout=5']
    alias = command(*bus, 'call', SERVICE, '/org/freedesktop/secrets',
                    'org.freedesktop.Secret.Service', 'ReadAlias', 's', 'default')
    require(alias == f'o "{LOGIN}"', 'Login is not the default collection')
    locked = command(*bus, 'get-property', SERVICE, LOGIN,
                     'org.freedesktop.Secret.Collection', 'Locked')
    require(locked == 'b false', 'Login was locked before the first item request')
    if phase == 'write':
        command('secret-tool', 'store', '--label=MyArch fixture', 'myarch-test', 'login', data=marker)
    require(command('secret-tool', 'lookup', 'myarch-test', 'login') == marker,
            'Synthetic item was not recovered')
    data = (Path.home() / '.local/share/keyrings/login.keyring').read_bytes()
    require(marker.encode() not in data, 'Synthetic item was present verbatim on disk')
    pid = command(*bus, 'call', 'org.freedesktop.DBus', '/org/freedesktop/DBus',
                  'org.freedesktop.DBus', 'GetConnectionUnixProcessID', 's', SERVICE)
    status.write_text(pid)


def wait_for(path):
    for _ in range(200):
        if path.exists():
            return
        time.sleep(0.1)
    raise RuntimeError(f'Guest login did not reach {path.name}')


def owned_path(path, account, text=None):
    owner = pwd.getpwnam(account)
    if text is None:
        path.mkdir(mode=0o700)
    else:
        path.write_text(text)
        path.chmod(0o400)
    os.chown(path, owner.pw_uid, owner.pw_gid)


def test():
    require(os.geteuid() == 0 and 'myarch.security=login' in Path('/proc/cmdline').read_text().split()
            and command('systemd-detect-virt', '--vm') in ('kvm', 'qemu'),
            'Run this probe inside its disposable QEMU guest')
    command('systemctl', 'start', 'dbus.service', 'systemd-logind.service')
    command('busctl', '--system', '--timeout=5', 'status', 'org.freedesktop.login1')
    command('useradd', '-m', '-s', '/bin/bash', ACCOUNT)
    password = secrets.token_hex(24)
    command('chpasswd', data=f'{ACCOUNT}:{password}\n')
    STATE.mkdir(mode=0o711)
    owned_path(STATE / 'greeter', 'greeter')
    owned_path(STATE / 'password', 'greeter', password)
    owned_path(STATE / 'session', ACCOUNT)
    owned_path(STATE / 'marker', ACCOUNT, secrets.token_hex(24))
    disabled = AUTH_MODULE.with_suffix('.disabled')
    for phase in ('reject', 'write', 'read', 'console'):
        if phase == 'console':
            AUTH_MODULE.rename(disabled)
        (STATE / 'phase').write_text(phase)
        try:
            command('systemctl', 'start', 'greetd.service')
            if phase == 'reject':
                wait_for(STATE / 'greeter' / 'rejected')
            else:
                wait_for(STATE / 'greeter' / (phase + '-returned'))
                require((STATE / 'session' / phase).is_file(), f'The {phase} session failed')
            print(f'MYARCH-KEYRING {phase}: pass', flush=True)
        except RuntimeError:
            for role in ('greeter', 'session'):
                log = STATE / role / 'error.log'
                if log.exists():
                    print(log.read_text(), flush=True)
            print(command('journalctl', '--no-pager', '-b', '-n', '30', '-u', 'greetd.service'), flush=True)
            raise
        finally:
            command('systemctl', 'stop', 'greetd.service')
            if phase == 'console':
                disabled.rename(AUTH_MODULE)
    sessions = STATE / 'session'
    require((sessions / 'write').read_text() != (sessions / 'read').read_text(),
            'Both logins used the same keyring daemon')
    print('MYARCH-KEYRING distinct providers: pass', flush=True)


def run_session_step(role, callback, *args):
    try:
        callback(*args)
    except (RuntimeError, OSError, struct.error, subprocess.TimeoutExpired) as error:
        with (STATE / role / 'error.log').open('a') as file:
            print(error, file=file)
        sys.exit(1)


if __name__ == '__main__':
    if sys.argv[1:] == ['greeter']:
        run_session_step('greeter', greeter)
    elif len(sys.argv) == 3 and sys.argv[1] == 'session':
        run_session_step('session', session, sys.argv[2])
    elif sys.argv[1:] == ['test']:
        test()
    else:
        sys.exit('Expected greeter, session or test')
