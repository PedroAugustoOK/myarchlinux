"""Boot one integration phase with QEMU and an isolated serial console."""

import argparse
import os
from pathlib import Path
import selectors
import shutil
import stat
import subprocess
import sys
import tempfile
import time


def disk_arguments(images, mode):
    if mode == 'provision':
        disks = [('plain', 'plain', 'snapshot=on'), ('root', 'root', ''),
                 ('template', 'plain', 'readonly=on'), ('backup', 'backup', ''),
                 ('keys', 'keys', 'readonly=on')]
    elif mode == 'restore':
        disks = [('plain', 'plain', 'snapshot=on'), ('restore', 'restore', ''),
                 ('backup', 'backup', 'readonly=on'), ('keys', 'keys', 'readonly=on')]
    else:
        disks = [('root', 'root', '')]

    for serial, name, options in disks:
        path = images / f'{name}.raw'
        if not stat.S_ISREG(path.lstat().st_mode) or path.stat().st_nlink != 1:
            raise ValueError(f'Expected a private regular disk image: {path}')
        if ',' in str(path):
            raise ValueError(f'Unexpected comma in disk image path: {path}')
        drive = f'if=none,id={serial},format=raw,file={path}'
        if options:
            drive += ',' + options
        yield from ('-drive', drive, '-device', f'virtio-blk-pci,drive={serial},serial=myarch-{serial}')


def boot(args, nvram):
    root = ('root=/dev/mapper/myarch-root cryptdevice=/dev/vda:myarch-root'
            if args.mode in ('login', 'recovery') else 'root=/dev/vda')
    cmdline = (f'{root} rw rootwait console=ttyS0,115200n8 loglevel=3 '
               f'systemd.show_status=0 systemd.mask=serial-getty@ttyS0.service '
               f'myarch.security={args.mode}')
    command = [args.qemu, '-L', args.qemu_data, '-machine', 'q35,accel=kvm',
               '-cpu', 'host', '-smp', '2', '-m', '1536', '-display', 'none',
               '-serial', 'stdio', '-monitor', 'none', '-nic', 'none', '-no-reboot',
               '-drive', f'if=pflash,format=raw,unit=0,readonly=on,file={args.firmware}',
               '-drive', f'if=pflash,format=raw,unit=1,file={nvram}',
               '-kernel', args.kernel, '-initrd', args.initramfs, '-append', cmdline]
    command.extend(disk_arguments(args.images, args.mode))
    credentials = {'login': ('wrong', 'daily'), 'recovery': ('recovery',)}.get(args.mode, ())
    marker = f'MYARCH-SECURITY {args.mode}: pass'.encode()
    output = bytearray()
    prompts = 0
    with subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT) as guest, selectors.DefaultSelector() as ready:
        ready.register(guest.stdout, selectors.EVENT_READ)
        deadline = time.monotonic() + 220
        try:
            while time.monotonic() < deadline:
                if not ready.select(timeout=1):
                    continue
                chunk = os.read(guest.stdout.fileno(), 65536)
                if not chunk:
                    break
                output.extend(chunk)
                sys.stdout.buffer.write(chunk)
                sys.stdout.buffer.flush()
                if output.count(b'Enter passphrase for') > prompts:
                    if prompts >= len(credentials):
                        raise RuntimeError('The guest asked for an unexpected disk credential')
                    key = (args.keys / credentials[prompts]).read_bytes()
                    guest.stdin.write(key + b'\n')
                    guest.stdin.flush()
                    prompts += 1
            else:
                raise RuntimeError('Guest did not finish within the phase deadline')
            if guest.wait(timeout=10) != 0 or marker not in output or prompts != len(credentials):
                raise RuntimeError(f'The guest did not pass the {args.mode} phase')
        finally:
            if guest.poll() is None:
                guest.kill()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('provision', 'login', 'recovery', 'restore'))
    for option in ('qemu', 'qemu-data', 'firmware', 'firmware-vars', 'kernel', 'initramfs', 'images', 'keys'):
        parser.add_argument(f'--{option}', required=True, type=lambda value: Path(value).absolute())
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='myarch-ovmf-') as directory:
        nvram = Path(directory) / 'vars.fd'
        shutil.copyfile(args.firmware_vars, nvram)
        boot(args, nvram)


if __name__ == '__main__':
    main()
