#!/usr/bin/bash
# Test runner for the disposable QEMU guest. The attached disks are fixtures.
set -euo pipefail

case "$(systemd-detect-virt --vm)" in kvm|qemu) ;; *) exit 1 ;; esac
read -ra arguments < /proc/cmdline
mode=
for argument in "${arguments[@]}"; do
    case "$argument" in myarch.security=*) mode=${argument#*=} ;; esac
done
test -d /sys/firmware/efi

trusted_fixture() {
    local disk=/dev/disk/by-id/virtio-myarch-$1
    test -b "$disk"
    test "$(lsblk --nodeps -no TYPE "$disk")" = disk
    printf '%s\n' "$disk"
}

prepare_writable_fixture() {
    local disk
    disk=$(trusted_fixture "$1")
    test "$(blockdev --getro "$disk")" = 0
    test "$(lsblk --noheadings --raw --output MOUNTPOINTS "$disk")" = ''
    printf '%s\n' "$disk"
}

verify_passphrase() {
    cryptsetup open --test-passphrase --type luks2 --key-file "$1" "$2"
}

sha256_manifest() {
    (cd "$1" && sha256sum marker)
}

open_fixture_keys() {
    local disk
    disk=$(trusted_fixture keys)
    test "$(blockdev --getro "$disk")" = 1
    mkdir -p /run/fixture-{keys,backup,root}
    mount -t ext4 -o ro "$disk" /run/fixture-keys
}

unencrypted_root_fixture() {
    local expected
    expected=$(trusted_fixture plain)
    test "$(findmnt --noheadings --output MAJ:MIN --target /)" = "$(lsblk --nodeps -no MAJ:MIN "$expected")"
}

case "$mode" in
    provision)
        unencrypted_root_fixture
        open_fixture_keys
        disk=$(prepare_writable_fixture root)
        backup=$(prepare_writable_fixture backup)
        template=$(trusted_fixture template)
        test "$(blockdev --getro "$template")" = 1
        # The bounded KDF settings here are for generated test inputs only.
        cost=(--pbkdf argon2id --pbkdf-memory 65536 --iter-time 350)
        cryptsetup luksFormat --batch-mode --type luks2 "${cost[@]}" --key-file /run/fixture-keys/daily "$disk"
        cryptsetup luksAddKey --batch-mode "${cost[@]}" --key-file /run/fixture-keys/daily "$disk" /run/fixture-keys/recovery
        verify_passphrase /run/fixture-keys/daily "$disk"
        verify_passphrase /run/fixture-keys/recovery "$disk"
        invalid_status=0
        verify_passphrase /run/fixture-keys/wrong "$disk" || invalid_status=$?
        test "$invalid_status" = 2
        printf 'MYARCH-LUKS daily and recovery accepted, wrong key rejected\n'

        cryptsetup open --key-file /run/fixture-keys/daily "$disk" myarch-root
        dd if="$template" of=/dev/mapper/myarch-root bs=16M conv=fsync status=none
        mount /dev/mapper/myarch-root /run/fixture-root
        mkdir /run/fixture-root/var/lib/myarch-fixture
        head -c 4096 /dev/urandom > /run/fixture-root/var/lib/myarch-fixture/marker
        sha256_manifest /run/fixture-root/var/lib/myarch-fixture > /run/fixture-root/var/lib/myarch-fixture/SHA256SUMS

        cryptsetup luksFormat --batch-mode --type luks2 "${cost[@]}" --key-file /run/fixture-keys/backup "$backup"
        cryptsetup open --key-file /run/fixture-keys/backup "$backup" myarch-backup
        mkfs.ext4 -q /dev/mapper/myarch-backup
        mount /dev/mapper/myarch-backup /run/fixture-backup
        chmod 700 /run/fixture-backup
        umask 077
        cryptsetup luksHeaderBackup "$disk" --header-backup-file /run/fixture-backup/header
        cp /run/fixture-root/var/lib/myarch-fixture/{marker,SHA256SUMS} /run/fixture-backup/
        umount /run/fixture-{root,backup,keys}
        cryptsetup close myarch-root
        cryptsetup close myarch-backup
        printf 'MYARCH-LUKS provisioned synthetic root and encrypted backup\n'
        ;;
    login|recovery)
        test -b /dev/mapper/myarch-root
        test "$(findmnt --noheadings --output MAJ:MIN --target /)" = "$(lsblk --nodeps -no MAJ:MIN /dev/mapper/myarch-root)"
        (cd /var/lib/myarch-fixture && sha256sum --check SHA256SUMS)
        printf 'MYARCH-LUKS UEFI boot from encrypted root: %s\n' "$mode"
        if [[ $mode == login ]]; then
            /usr/bin/python /opt/myarch-security/keyring.py test
        fi
        ;;
    restore)
        unencrypted_root_fixture
        open_fixture_keys
        copy=$(prepare_writable_fixture restore)
        backup=$(trusted_fixture backup)
        test "$(blockdev --getro "$backup")" = 1
        cryptsetup open --readonly --key-file /run/fixture-keys/backup "$backup" myarch-backup
        mount -o ro,noload /dev/mapper/myarch-backup /run/fixture-backup
        # Destroy only the keyslots on the separately identified virtual copy.
        verify_passphrase /run/fixture-keys/recovery "$copy"
        cryptsetup luksErase --batch-mode "$copy"
        cryptsetup luksDump --dump-json-metadata "$copy" |
            python -c 'import json, sys; sys.exit(bool(json.load(sys.stdin)["keyslots"]))'
        if verify_passphrase /run/fixture-keys/recovery "$copy"; then
            exit 1
        fi
        cryptsetup luksHeaderRestore --batch-mode "$copy" --header-backup-file /run/fixture-backup/header
        cryptsetup open --key-file /run/fixture-keys/recovery "$copy" myarch-restored
        mount /dev/mapper/myarch-restored /run/fixture-root
        destination=/run/fixture-root/var/lib/myarch-fixture
        (cd "$destination" && sha256sum --check /run/fixture-backup/SHA256SUMS)
        rm "$destination/marker"
        test ! -e "$destination/marker"
        cp /run/fixture-backup/marker "$destination/"
        (cd "$destination" && sha256sum --check /run/fixture-backup/SHA256SUMS)
        umount /run/fixture-{root,backup,keys}
        cryptsetup close myarch-restored
        cryptsetup close myarch-backup
        printf 'MYARCH-LUKS restored header and file on the virtual copy\n'
        ;;
    *) exit 1 ;;
esac
printf 'MYARCH-SECURITY %s: pass\n' "$mode"
