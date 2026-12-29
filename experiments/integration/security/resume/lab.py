"""Exercise Btrfs hibernation in a private UEFI guest. Never attach a host block device."""

import argparse
import os
import re
import secrets
import selectors
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

SOURCE = Path(__file__).resolve().parent
KERNEL = Path("/usr/lib/modules") / os.uname().release / "vmlinuz"


def run(*command, **options):
    subprocess.run(command, check=True, **options)


def prepare():
    for name in ("daily", "recovery", "wrong"):
        Path(name).write_text(secrets.token_hex(32))
    with open("disk.raw", "xb") as disk:
        disk.truncate(4 * 1024**3)
    run(
        "cryptsetup",
        "luksFormat",
        "--type",
        "luks2",
        "--batch-mode",
        "--key-file",
        "daily",
        "disk.raw",
    )
    run("cryptsetup", "luksAddKey", "--key-file", "daily", "disk.raw", "recovery")
    run(
        "cryptsetup",
        "luksHeaderBackup",
        "disk.raw",
        "--header-backup-file",
        "header.bin",
    )
    Path("install").mkdir()
    Path("hooks").mkdir()
    Path("install/myarchtest").write_text("build() { add_runscript; }\n")
    shutil.copyfile(SOURCE / "guest.sh", "hooks/myarchtest")
    run(
        "mkinitcpio",
        "--nopost",
        "-k",
        os.uname().release,
        "-c",
        SOURCE / "mkinitcpio.conf",
        "-g",
        Path.cwd() / "lab.img",
        env={
            **os.environ,
            "MKINITCPIO_INSTALL": f"{Path.cwd()}/install:/usr/lib/initcpio/install",
            "MKINITCPIO_HOOKS": f"{Path.cwd()}/hooks:/usr/lib/initcpio/hooks",
        },
    )


def restore_copy():
    run("cp", "--sparse=always", "disk.raw", "restore.raw")
    run("cryptsetup", "luksErase", "--batch-mode", "restore.raw")
    check = [
        "cryptsetup",
        "open",
        "--test-passphrase",
        "--key-file",
        "daily",
        "restore.raw",
    ]
    if subprocess.run(check, check=False).returncode == 0:
        raise RuntimeError("Test copy unexpectedly still accessible")
    run(
        "cryptsetup",
        "luksHeaderRestore",
        "--batch-mode",
        "--header-backup-file",
        "header.bin",
        "restore.raw",
    )
    run(*check)


def build_esp(mode, offset):
    with open("esp.raw", "wb") as esp:
        esp.truncate(192 * 1024**2)
    run("mformat", "-i", "esp.raw", "-F", "::")
    run(
        "mmd",
        "-i",
        "esp.raw",
        "::/EFI",
        "::/EFI/BOOT",
        "::/loader",
        "::/loader/entries",
    )
    extra = (
        "noresume"
        if mode != "hibernate"
        else f"resume=/dev/mapper/myarch-root resume_offset={offset}"
    )
    Path("entry").write_text(
        "title MyArch test\nlinux /linux\ninitrd /initramfs.img\n"
        "options console=ttyS0,115200n8 loglevel=4 cryptdevice=/dev/vdb:myarch-root "
        f"root=/dev/mapper/myarch-root rootflags=subvol=@ rw myarchlab={mode} {extra}\n"
    )
    for source, target in (
        ("/usr/lib/systemd/boot/efi/systemd-bootx64.efi", "EFI/BOOT/BOOTX64.EFI"),
        (KERNEL, "linux"),
        ("lab.img", "initramfs.img"),
        ("entry", "loader/entries/arch.conf"),
    ):
        run("mcopy", "-oi", "esp.raw", source, "::/" + target)


def boot(args, mode, offset=None):
    if mode != "resume":
        build_esp(mode, offset)
        shutil.copyfile(args.firmware / "OVMF_VARS.4m.fd", "nvram")
    disk = "restore.raw" if mode == "recovery" else "disk.raw"
    command = [
        "qemu-system-x86_64",
        "-L",
        str(args.qemu_data),
        "-machine",
        "q35,accel=kvm",
        "-smp",
        "2",
        "-cpu",
        "host",
        "-m",
        "2560",
        "-display",
        "none",
        "-nic",
        "none",
        "-monitor",
        "none",
        "-serial",
        "stdio",
        "-no-reboot",
        "-drive",
        f"if=pflash,format=raw,unit=0,readonly=on,file={args.firmware}/OVMF_CODE.4m.fd",
        "-drive",
        "if=pflash,format=raw,unit=1,file=nvram",
        "-drive",
        "if=none,id=esp,format=raw,file=esp.raw",
        "-device",
        "virtio-blk-pci,drive=esp,bootindex=1",
        "-drive",
        f"if=none,id=luks,format=raw,file={disk}",
        "-device",
        "virtio-blk-pci,drive=luks,serial=myarch-lab-luks",
    ]
    keys = {"prepare": ("wrong", "daily"), "recovery": ("recovery",)}.get(
        mode, ("daily",)
    )
    output = bytearray()
    sent = 0
    print(f"Running {mode}", flush=True)
    # Never persist or forward the serial console. Firmware and early tty may echo input.
    with (
        subprocess.Popen(
            command,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        ) as guest,
        selectors.DefaultSelector() as ready,
    ):
        ready.register(guest.stdout, selectors.EVENT_READ)
        deadline = time.monotonic() + 120
        try:
            while time.monotonic() < deadline:
                if not ready.select(timeout=1):
                    continue
                chunk = os.read(guest.stdout.fileno(), 65536)
                if not chunk:
                    break
                output.extend(chunk)
                if output.count(b"Enter passphrase for") > sent:
                    if sent == len(keys):
                        raise RuntimeError("Unexpected additional passphrase prompt")
                    time.sleep(0.3)
                    guest.stdin.write(Path(keys[sent]).read_bytes() + b"\n")
                    guest.stdin.flush()
                    sent += 1
                if b"Kernel panic" in output or b"MYARCH: FAIL" in output:
                    raise RuntimeError(f"Guest failed in {mode}")
            if guest.wait(timeout=3) != 0 or sent != len(keys):
                raise RuntimeError(f"UEFI guest failed in {mode}")
        finally:
            if guest.poll() is None:
                guest.kill()

    if mode == "hibernate":
        if b"MYARCH: saving" not in output or b"MYARCH: resumed" in output:
            raise RuntimeError("Guest did not power down with a saved session")
    elif b"MYARCH: pass" not in output or (
        mode == "resume" and b"MYARCH: resumed" not in output
    ):
        raise RuntimeError(f"Missing guest success marker in {mode}")
    if mode == "prepare":
        if b"No key available" not in output:
            raise RuntimeError("Missing wrong credential rejection")
        return int(re.search(rb"MYARCH: offset (\d+)", output)[1])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--firmware", type=Path, default=Path("/usr/share/edk2/x64"))
    parser.add_argument("--qemu-data", type=Path, default=Path("/usr/share/qemu"))
    args = parser.parse_args()
    if not os.getuid():
        parser.error("Use a regular account with KVM access")
    args.firmware = args.firmware.resolve(strict=True)
    args.qemu_data = args.qemu_data.resolve(strict=True)
    if "," in str(args.firmware):
        parser.error("Unexpected comma in firmware path")
    os.umask(0o077)
    with tempfile.TemporaryDirectory(prefix="myarch-resume-", dir="/tmp") as temp:
        os.chdir(temp)
        prepare()
        offset = boot(args, "prepare")
        restore_copy()
        boot(args, "recovery")
        boot(args, "hibernate", offset)
        boot(args, "resume")
        print("Encrypted resume passed")


if __name__ == "__main__":
    main()
