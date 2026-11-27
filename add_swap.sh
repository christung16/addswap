#!/bin/bash

swapoff -a
echo "It takes a few minutes, be patient!!"
dd if=/dev/zero of=/mnt/swap bs=1024 count=4M
chmod 0600 /mnt/swap
mkswap /mnt/swap
swapon /mnt/swap
grep -qF swap /etc/fstab || echo "/mnt/swap       swap    swap    default 0       0" >> /etc/fstab 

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
