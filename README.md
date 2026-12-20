# Razer Blade lid fix for Linux

Stops a Razer Blade from going back to sleep about 30 seconds after you open the lid.

## Symptoms

- You close the lid and the laptop sleeps normally.
- You open it and it wakes, then suspends again about 30 seconds later, over and over.
- `journalctl -b | grep -i "lid "` shows `Lid closed.` with no `Lid opened.` after waking.

## Cause

On wake, the firmware's ACPI `_WAK` method aborts:

```
ACPI Error: No handler for Region [VRTC] [SystemCMOS]
ACPI Error: Aborting method \_SB.PCI0.LPCB.EC0.RTEC due to previous error (AE_NOT_EXIST)
ACPI Error: Aborting method \_WAK due to previous error (AE_NOT_EXIST)
```

The firmware then keeps reporting the lid as closed, even when it is open
(`cat /proc/acpi/button/lid/*/state`). systemd-logind rechecks the lid after its
30-second holdoff, believes it is shut, and suspends again.

The link between the `_WAK` error and the stuck lid state is inferred from the
logs, not confirmed by decompiling the firmware tables.

## Fix

Boot with `button.lid_init_state=open`, which makes the kernel report the lid as
open on boot and on resume instead of trusting the firmware.

Try it first (lasts until reboot):

```bash
echo open | sudo tee /sys/module/button/parameters/lid_init_state
```

Close the lid for at least 20 seconds so the laptop fully sleeps, then open it and
use it for a minute. If it stays awake, make it permanent:

```bash
sudo ./install.sh
```

Reboot, then check that `open` is in brackets:

```bash
cat /sys/module/button/parameters/lid_init_state
```

To undo it, run `sudo ./uninstall.sh` and reboot.

## Tested on

- Razer Blade 15 Base Model (Early 2021), RZ09-0369, BIOS 1.00
- Ubuntu 26.04.1 LTS, kernel 7.0.0-48-generic, systemd 259

The scripts need GRUB and `update-grub` (Ubuntu and similar). On other setups, add
`button.lid_init_state=open` to your kernel command line yourself.

## Side effect

The kernel assumes the lid is open after every wake, so if something wakes the
laptop while the lid is shut, it may stay awake.
