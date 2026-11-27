#!/bin/bash

swapoff -a
echo "It takes a few minutes, be patient!!"
dd if=/dev/zero of=/mnt/swap bs=1024 count=8M
chmod 0600 /mnt/swap
mkswap /mnt/swap
swapon /mnt/swap
grep -qF swap /etc/fstab || echo "/mnt/swap       swap    swap    default 0       0" >> /etc/fstab 

tmpfs_entry="tmpfs           /tmp    tmpfs   defaults,size=5G 0       0"
if grep -qE '^[[:space:]]*tmpfs[[:space:]]+/tmp[[:space:]]+tmpfs[[:space:]]+' /etc/fstab; then
    sed -i -E "s|^[[:space:]]*tmpfs[[:space:]]+/tmp[[:space:]]+tmpfs[[:space:]]+.*|$tmpfs_entry|" /etc/fstab
else
    echo "$tmpfs_entry" >> /etc/fstab
fi

if mountpoint -q /tmp; then
    mount -o remount,size=4G /tmp
else
    mount /tmp
fi

swappiness_files=()
while IFS= read -r file; do
    swappiness_files+=("$file")
done < <(grep -lE '^[[:space:]]*vm\.swappiness[[:space:]]*=' \
    /etc/sysctl.conf /etc/sysctl.d/*.conf 2>/dev/null)

if ((${#swappiness_files[@]})); then
    for file in "${swappiness_files[@]}"; do
        sed -i -E 's/^[[:space:]]*vm\.swappiness[[:space:]]*=.*/vm.swappiness = 20/' "$file"
    done
elif [[ -f /etc/sysctl.conf ]]; then
    echo "vm.swappiness = 20" >> /etc/sysctl.conf
else
    echo "vm.swappiness = 20" > /etc/sysctl.d/99-swappiness.conf
fi
