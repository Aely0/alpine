#!bin/fish

if not set -q argv[1]
    echo "Device name missing"
    exit 1
end

set device $argv[1]
set main "$device"2
set efi "$device"1

set swap_size (math (cat /proc/meminfo | grep MemTotal | awk '{printf "%d", $2/1024}') x 2)M

apk add cfdisk btrfs-progs

# partition 1 512M EFI System
# partition 2 * Linux filesystem
cfdisk $device

modprobe -a vfat btrfs

mkfs.vfat -F32 $efi
mkfs.btrfs -f $main

mount $main /mnt

btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@cache
btrfs subvolume create /mnt/@log

umount /mnt

mount -o subvol=@ $main /mnt

mkdir -p /mnt/home
mkdir -p /mnt/var/cache
mkdir -p /mnt/var/log
mkdir -p /mnt/boot

mount -o subvol=@home $main /mnt/home
mount -o subvol=@cache $main /mnt/var/cache
mount -o subvol=@log $main /mnt/var/log

mount $efi /mnt/boot

setup-disk -m sys /mnt

btrfs filesystem mkswapfile --size $swap_size /mnt/swapfile
echo "/swapfile none swap defaults 0 0" >>/mnt/etc/fstab
chroot /mnt rc-update add swap boot
