# Atelier Plymouth — Artix/runit Edition

Version: `0.2.1-artix-runit`

Atelier Plymouth is a Plymouth script theme derived from the supplied Vortex Ubuntu theme. It keeps the animated Vortex ring composition and uses the cleaned Atelier sigil as its central mark. This edition targets **Artix Linux with runit**.

## Changes in this version

- Enlarges the central composition by 20% (`splash_scale=0.90`, previously `0.75`).
- Removes the graphical Plymouth progress bar and its unused `pb.png` asset. The theme remains animated, but no boot-progress bar is drawn.
- Reworks `silence-grub-loading` for Artix GRUB generator variants: it wraps `/etc/grub.d/10_linux`, runs the original unchanged, and filters only the generated `echo` commands for `Loading Linux ...` and `Loading initial ramdisk ...`. The original file is preserved and can be restored.
- Adds `configure-runit-splash` to disable only `agetty-tty1` in the active runit runlevel. TTY2–TTY6 are left untouched and remain available for recovery.
- Keeps the Artix Plymouth initramfs hook; no systemd units or Ubuntu/Debian commands are used.

## Requirements

Install the Artix packages from enabled repositories:

```sh
sudo pacman -S plymouth mkinitcpio grub
```

Confirm the Artix Plymouth mkinitcpio hook exists:

```sh
command -v plymouthd
command -v plymouth
mkinitcpio -L | grep -x plymouth
```

The final command must print `plymouth`.

## Install and enable the theme

Extract the archive and run:

```sh
cd atelier-plymouth-artix
chmod +x install enable-boot-splash silence-grub-loading configure-runit-splash test-plymouth
sudo ./install
sudo ./enable-boot-splash
```

`install` copies the theme to `/usr/share/plymouth/themes/atelier-plymouth` and selects it as the default. `enable-boot-splash` adds the `plymouth` mkinitcpio hook immediately after `udev`, ensures `quiet splash` is present in a conventional `/etc/default/grub`, rebuilds initramfs, and regenerates `/boot/grub/grub.cfg` when detected. It keeps configuration backups under `/var/backups/atelier-plymouth/`.

Keep the existing mkinitcpio hooks required by the machine (for example `btrfs`, `encrypt`, `lvm2`, or other storage hooks). Do not replace the complete `HOOKS` array with an example from this README.

## Hide GRUB's "Loading Linux" and "Loading initial ramdisk" messages

These messages are printed by GRUB menu-entry commands before the kernel starts. Kernel parameters such as `quiet` and `splash` cannot hide them. The earlier `0.2.0` helper expected two specific conditional source-code patterns; that assumption does not match every Artix GRUB `10_linux` generator.

Version `0.2.1` uses a generator wrapper instead of editing those internal conditions. It preserves the original `/etc/grub.d/10_linux`, executes it unchanged, and filters only generated GRUB `echo` commands whose text begins with `Loading Linux` or `Loading initial ramdisk`.

Run:

```sh
sudo ./silence-grub-loading
```

The helper:

1. Saves a timestamped copy of the original generator under `/var/backups/atelier-plymouth/grub/`.
2. Preserves a stable executable copy at `/var/lib/atelier-plymouth/grub/10_linux.original`.
3. Replaces `/etc/grub.d/10_linux` with a small wrapper that runs the original generator and filters only the two generated loading-message `echo` commands.
4. Runs `grub-mkconfig` to a temporary file, checks that menu entries remain and the loading-message commands are absent, then atomically updates `/boot/grub/grub.cfg`.
5. Backs up the previous generated GRUB configuration before replacing it.

Check the state:

```sh
sudo ./silence-grub-loading --check
```

A successful check requires the wrapper, the preserved original generator, and zero matching loading-message echo commands in the generated `grub.cfg`. A nonzero exit status means the change is incomplete.

Restore the original generator using the exact snapshot path printed by the helper:

```sh
sudo ./silence-grub-loading --restore /var/backups/atelier-plymouth/grub/TIMESTAMP-10_linux.original
```

To show the messages for a single future `grub-mkconfig` run, use:

```sh
sudo env ATELIER_GRUB_SHOW_LOADING=1 grub-mkconfig -o /boot/grub/grub.cfg
```

The wrapper filters generated menu-entry output; it does not edit GRUB's own `10_linux` source logic. Review `/etc/grub.d/10_linux` after GRUB package upgrades because package managers may replace it or create a `.pacnew` file. If the original generator has materially changed, restore/review the update before refreshing the preserved original.

## Runit console integration

During Atelier's successful boot test, Plymouth appeared after `agetty-tty1` was removed from the active runlevel. This edition provides a reversible helper for that tested configuration:

```sh
sudo ./configure-runit-splash disable
```

It resolves the active service directory through `/run/runit/service` and removes only its `agetty-tty1` symlink, after verifying that the symlink points to `/etc/runit/sv/agetty-tty1`. If present, the link is backed up under `/var/backups/atelier-plymouth/runit/`. It does not disable agetty on TTY2–TTY6.

Check status:

```sh
sudo ./configure-runit-splash status
```

Restore tty1 if required:

```sh
sudo ./configure-runit-splash restore
```

The active runlevel directory is expected to be under `/etc/runit/runsvdir/`. The helper refuses to modify a different service directory or an unexpected `agetty-tty1` object.

## Test the theme while logged in

```sh
sudo ./test-plymouth
```

This shows the theme and a short preview message without sending progress updates. To test password and question prompts:

```sh
sudo ./test-plymouth prompt
```

Do not use prompt mode while another application expects keyboard input. The test script detects whether Plymouth was already running and does not terminate a daemon it did not start.

## Rebuild and verify initramfs / GRUB

After installing or changing the theme:

```sh
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

Verify the initramfs contains Plymouth and the Atelier theme:

```sh
sudo lsinitcpio -l /boot/initramfs-linux.img | grep -Ei 'plymouth|atelier-plymouth'
```

Replace the image path with the actual image configured in `/etc/mkinitcpio.d/*.preset` if using a different kernel or preset.

Verify the active kernel command line after reboot:

```sh
cat /proc/cmdline
```

It should include `quiet splash`. Verify the generated GRUB config no longer includes the two `echo 'Loading ...'` lines:

```sh
sudo grep -nE "^[[:space:]]*echo[[:space:]]*['\"]Loading (Linux|initial ramdisk)" /boot/grub/grub.cfg
```

No output is expected from the last command.

## Scope and limitations

- The Plymouth hook starts `plymouthd` from initramfs. The theme package does not start a second daemon from runit.
- This package does not yet add a custom SDDM `DisplayCommand` or shutdown/reboot splash integration. Those should be added only after a separate test confirms the desired display-manager handoff behavior.
- The GRUB quieting helper patches the generator script; its backup and restore option are provided because package updates may replace that file.
- Disabling `agetty-tty1` is a tested workaround for this Atelier setup, not a recommendation to disable all virtual-terminal gettys.

## ISO integration

See [`docs/ISO-INTEGRATION.md`](docs/ISO-INTEGRATION.md). The theme is mirrored under `iso-overlay/usr/share/plymouth/themes/atelier-plymouth/`. The ISO build must include the `plymouth` package, the Artix `plymouth` mkinitcpio hook, the theme selection, `quiet splash`, and the matching GRUB/runit policy before generating the live initramfs.

## License and upstream

This is a derivative of the supplied Vortex Ubuntu Plymouth theme. The upstream GPL-2.0 license is retained in `LICENSE`. Preserve this notice and license when redistributing modified versions.
