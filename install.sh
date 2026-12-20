#!/bin/sh
# Adds button.lid_init_state=open to the kernel command line through GRUB.
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this with sudo." >&2
    exit 1
fi
if ! command -v update-grub >/dev/null; then
    echo "update-grub not found; add button.lid_init_state=open to your kernel command line manually." >&2
    exit 1
fi

mkdir -p /etc/default/grub.d
echo 'GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT button.lid_init_state=open"' \
    > /etc/default/grub.d/razer-lid.cfg
update-grub
echo "Installed. Reboot to apply."
