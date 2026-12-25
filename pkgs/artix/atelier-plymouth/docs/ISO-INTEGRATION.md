# Integrating Atelier Plymouth into the Artix ISO

The `iso-overlay/usr/share/plymouth/themes/atelier-plymouth/` directory contains the theme assets and Plymouth descriptor. Merge this `usr/` tree into the ISO's root filesystem overlay.

## Live image requirements

1. Include the Artix `plymouth` package and `mkinitcpio`.
2. Ensure the `plymouth` mkinitcpio hook is present immediately after `udev` in the live image's `/etc/mkinitcpio.conf`.
3. Ensure `/etc/plymouth/plymouthd.conf` selects `atelier-plymouth`, or run `plymouth-set-default-theme atelier-plymouth` during image construction.
4. Use `quiet splash` in the live kernel command line.
5. Generate the live initramfs only after the Plymouth package, theme, and hook are present.
6. For the runit profile, do not start `agetty-tty1` on the boot VT while Plymouth owns that console. Keep tty2–tty6 for recovery.
7. Apply the GRUB loading-message suppression policy to the build image's `/etc/grub.d/10_linux` before generating its `/boot/grub/grub.cfg`. The host-side helper `silence-grub-loading` demonstrates the guarded edit and validation; do not hand-edit the generated GRUB config.

## Build-time verification

Check that the initramfs archive contains:

- `usr/bin/plymouth` and `usr/bin/plymouthd`
- `hooks/plymouth`
- `usr/share/plymouth/themes/atelier-plymouth/atelier-plymouth.plymouth`
- `usr/share/plymouth/themes/atelier-plymouth/atelier-plymouth.script`
- the logo, background, and animation frame PNG files

Check the generated GRUB config for `quiet splash` on the Linux command line and confirm it does not contain `echo 'Loading Linux ...'` or `echo 'Loading initial ramdisk ...'` in the relevant entries.

## Runtime policy

The theme itself is independent of the init system, but this ISO profile targets runit. The successful installed-system test showed the splash after `agetty-tty1` was removed from the active runlevel. Do not disable tty2–tty6. No systemd units are used or required.
