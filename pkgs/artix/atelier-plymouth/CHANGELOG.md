# Changelog

## 0.2.1-artix-runit

- Reworked `silence-grub-loading`: the previous release only recognized two conditional source-code patterns and did not support the unconditional `echo` generation used by the user's Artix GRUB script.
- The helper now wraps the original `/etc/grub.d/10_linux` generator, captures its generated menu-entry fragment, and filters only the `echo 'Loading Linux ...'` and `echo 'Loading initial ramdisk ...'` commands.
- Preserves the untouched original generator in `/var/lib/atelier-plymouth/grub/10_linux.original` and timestamped snapshots under `/var/backups/atelier-plymouth/grub/`.
- Makes `--check` fail when the wrapper is absent, its preserved original is missing, or generated `grub.cfg` still contains the loading-message echo commands.
- Adds a passthrough escape hatch: `ATELIER_GRUB_SHOW_LOADING=1` temporarily shows the original GRUB loading messages during `grub-mkconfig`.
- No direct edit is made to GRUB's internal source conditions; filtering is based on the generated GRUB commands, so it supports unconditional and conditional `10_linux` formats.


## 0.2.0-artix-runit

- Confirmed and documented the working Artix mkinitcpio Plymouth hook and runit boot path.
- Increased the Vortex composition scale from 0.75 to 0.90 (20% larger).
- Removed the graphical boot progress-bar callback and its unused `pb.png` asset.
- Added a reversible helper to suppress GRUB's generated "Loading Linux" and "Loading initial ramdisk" messages at the `/etc/grub.d/10_linux` generator level.
- Added a reversible runit helper to disable only `agetty-tty1`, retaining tty2 through tty6 for recovery terminals.
- Updated the test harness, ISO overlay, and documentation for the runit-based Atelier variant.

## 0.1.0-artix

- Replaced Ubuntu/Debian installation assumptions (`update-alternatives`, `update-initramfs`) with an Artix-oriented theme installer and mkinitcpio/GRUB activation helper.
- Added preflight checks for the Plymouth daemon, CLI, and mkinitcpio hook.
- Added backup and rollback behavior for mkinitcpio/GRUB configuration edits.
- Added a test harness with daemon ownership tracking.
- Added ISO overlay guidance and rootfs theme overlay.
- Enlarged the Atelier sigil in the animation and corrected an upstream local image-width reference typo in the Vortex script.
- No init-system-specific service is installed until the Atelier Artix image's init system is fixed.
