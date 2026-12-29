#!/usr/bin/ash
run_hook() {
    [ "$(cat /sys/block/vdb/serial)" = myarch-lab-luks ] || return 1
    [ "$(getarg myarchlab)" ] || return 1
    echo "MYARCH: unlocked"
    ( set -e; lab )
    if [ "$?" = 0 ]; then
        echo "MYARCH: pass"
    else
        echo "MYARCH: FAIL"
    fi
    sync
    poweroff -f
    sleep 10
}
lab() {
    disk=/dev/mapper/myarch-root
    [ -b "$disk" ]
    mode=$(getarg myarchlab)
    mkdir -p /mnt
    if [ "$mode" = prepare ]; then
        mkfs.btrfs "$disk"
        mount "$disk" /mnt
        for sub in @ @home @log @pkg @swap; do
            btrfs subvolume create "/mnt/$sub"
        done
        echo test > /mnt/@/fixture
        chmod 700 /mnt/@swap
        btrfs filesystem mkswapfile --size 2G /mnt/@swap/swapfile
        n=$(btrfs inspect-internal map-swapfile -r /mnt/@swap/swapfile)
        echo "MYARCH: offset $n"
        umount /mnt
        return
    fi
    mount -o subvol=@ "$disk" /mnt
    [ "$(cat /mnt/fixture)" = test ]
    for dir in home log pkg swap; do
        mkdir -p /mnt/$dir
        mount -o subvol=@$dir "$disk" /mnt/$dir
    done
    if [ "$mode" = hibernate ]; then
        [ "$(cat /sys/power/resume)" = "$(cat /sys/block/dm-0/dev)" ]
        [ "$(cat /sys/power/resume_offset)" = "$(btrfs inspect-internal map-swapfile -r /mnt/swap/swapfile)" ]
        swapon /mnt/swap/swapfile
        cat /proc/swaps
        [ ! -e /mnt/once ]
        touch /mnt/once
        sync
        before=$(cat /proc/sys/kernel/random/boot_id)
        echo shutdown > /sys/power/disk
        echo 'MYARCH: saving'
        echo disk > /sys/power/state
        [ "$before" = "$(cat /proc/sys/kernel/random/boot_id)" ]
        echo 'MYARCH: resumed'
        swapoff /mnt/swap/swapfile
    fi
    for dir in home log pkg swap; do umount /mnt/$dir; done
    umount /mnt
}
