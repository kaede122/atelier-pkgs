# Atelier Plymouth Artix/runit — Test Report

Package version: `0.2.1-artix-runit`

## 0.2.1 regression checks

- `sh -n silence-grub-loading`: passed.
- Wrapper fixture with unconditional GRUB loading-message `echo` commands: passed.
- Wrapper fixture with multiple Linux menu entries (six total loading-message commands): all six were filtered; kernel and initrd commands remained.
- `--check` returned success only after wrapper installation and generated-config verification.
- `--restore` restored the untouched generator and regenerated the unfiltered fixture config.
- The original generator remained unchanged in the fixture test; only `/etc/grub.d/10_linux` was replaced by the wrapper.


## Automated checks completed in the package build environment

- `sh -n install`: passed.
- `sh -n enable-boot-splash`: passed.
- `sh -n test-plymouth`: passed.
- `sh -n silence-grub-loading`: passed.
- `sh -n configure-runit-splash`: passed.
- Previous 0.2.0 helper fixture test (historical): passed only for the tested conditional generator format. It did not cover the unconditional Artix generator format reported by the user; this limitation is corrected in 0.2.1.
- Runit helper fixture test: passed. It disabled only `agetty-tty1`, preserved its symlink backup, reported status, and restored the service link; TTY2–TTY6 were not touched.
- Theme script structural checks: no progress-bar callback, no `pb.png` reference, and `splash_scale=0.90`.
- Theme assets mirrored to `iso-overlay`.

## Confirmed by the user's Artix/runit machine

- Active kernel command line contained `quiet splash loglevel=3 vt.global_cursor_default=0` after GRUB regeneration and reboot.
- `plymouthd` ran from initramfs with `--mode=boot`.
- `plymouth --ping` succeeded.
- Initramfs contained the Plymouth daemon, runtime hook, theme descriptor, script, Atelier logo assets, animation frames, and AMD `amdgpu` module.
- SDDM/Xorg started successfully.
- Plymouth splash became visible after `agetty-tty1` was removed from the active runit runlevel. TTY2–TTY6 remained enabled.

## Not yet verified on target hardware

- The larger 0.90 theme scale and removed progress bar have not yet been visually confirmed after installing this revision.
- The 0.2.1 `silence-grub-loading` wrapper must still be run on the target Artix machine; verify with `sudo ./silence-grub-loading --check` and inspect the regenerated `/boot/grub/grub.cfg`.
- Shutdown/reboot splash and SDDM handoff are not part of this revision.
- A real Artix ISO build with the updated theme, mkinitcpio hook, GRUB generator policy, and runit tty policy has not yet been boot-tested.
