#!/usr/bin/env bash
# Migrate an active NetworkManager installation with systemd-resolved disabled.
set -euo pipefail

drop_in=/etc/NetworkManager/conf.d/90-myarch-resolved.conf
resolver=/etc/resolv.conf
stub=/run/systemd/resolve/stub-resolv.conf
unit=systemd-resolved.service

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

check() {
    systemctl is-active --quiet NetworkManager.service || fail "NetworkManager must be active."
    [[ -f "$resolver" || -L "$resolver" ]] || fail "The existing $resolver must be a file or symlink."
    [[ ! -e "$drop_in" && ! -L "$drop_in" ]] || fail "The MyArch DNS drop-in already exists."
    [[ $(systemctl is-enabled "$unit" 2>/dev/null || :) == disabled ]] ||
        fail "$unit must begin disabled for this migration."
    [[ $(systemctl is-active "$unit" 2>/dev/null || :) == inactive ]] ||
        fail "$unit must begin inactive for this migration."
    timeout 10s getent ahosts archlinux.org >/dev/null || fail "DNS must work before the migration."
}

restore() {
    local snapshot=$1
    local replacement
    replacement=$(mktemp -d /etc/.myarch-dns-restore.XXXXXX) || return
    if ! cp -a -- "$snapshot/resolv.conf" "$replacement/resolv.conf" ||
        ! mv -Tf -- "$replacement/resolv.conf" "$resolver"; then
        return 1
    fi
    rmdir -- "$replacement"
    rm -f -- "$drop_in" || return
    nmcli general reload conf || return
    systemctl disable --now "$unit" || return
}

apply() {
    check
    backup_dir=$(mktemp -d /etc/.myarch-dns-before.XXXXXX)
    cp -a -- "$resolver" "$backup_dir/resolv.conf"
    printf 'Original resolver saved in %s\n' "$backup_dir"
    trap 'restore "$backup_dir" || printf "Automatic restoration failed. Use the saved backup in %s.\n" "$backup_dir" >&2' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    systemctl enable --now "$unit"
    printf '[main]\ndns=systemd-resolved\n' > "$drop_in"
    nmcli general reload conf
    [[ -f "$stub" ]] || fail "The systemd-resolved stub is unavailable."
    timeout 12s resolvectl query archlinux.org >/dev/null
    ln -s -- "$stub" "$backup_dir/stub-link"
    mv -Tf -- "$backup_dir/stub-link" "$resolver"
    timeout 12s getent ahosts archlinux.org >/dev/null

    trap - EXIT INT TERM
    printf 'DNS verified. To restore, run sudo bash %s --restore %s\n' "$0" "$backup_dir"
}

case ${1:---check} in
    --check)
        check
        printf 'DNS migration prerequisites passed.\n'
        ;;
    --apply)
        (( EUID == 0 )) || fail "Run --apply from a local terminal with sudo."
        apply
        ;;
    --restore)
        (( EUID == 0 )) || fail "Run --restore from a local terminal with sudo."
        snapshot_arg=${2:-}
        [[ "$snapshot_arg" =~ ^/etc/\.myarch-dns-before\.[a-zA-Z0-9]{6}$ &&
            -d "$snapshot_arg" && ! -L "$snapshot_arg" &&
            ( -f "$snapshot_arg/resolv.conf" || -L "$snapshot_arg/resolv.conf" ) ]] ||
            fail "Pass the original backup directory printed by --apply."
        restore "$snapshot_arg"
        timeout 10s getent ahosts archlinux.org >/dev/null
        printf 'Previous DNS configuration restored.\n'
        ;;
    *)
        fail "Usage: $0 [--check | --apply | --restore BACKUP]"
        ;;
esac
