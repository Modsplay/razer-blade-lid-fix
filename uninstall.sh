#!/bin/sh
# Removes the setting added by install.sh.
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this with sudo." >&2
    exit 1
fi

rm -f /etc/default/grub.d/razer-lid.cfg
update-grub
echo "Removed. Reboot to apply."
