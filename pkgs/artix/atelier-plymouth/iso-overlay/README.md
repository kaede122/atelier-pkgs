# ISO rootfs overlay

Copy the `usr/` tree in this directory into the Atelier Artix ISO rootfs overlay. This includes the Atelier Plymouth theme at `/usr/share/plymouth/themes/atelier-plymouth`.

The ISO profile must also install the `plymouth` package, select `atelier-plymouth`, include the `plymouth` mkinitcpio hook after `udev`, and generate the live initramfs after all theme files and hooks are present. For the runit profile, omit `agetty-tty1` from the active live runlevel while retaining tty2–tty6.

The GRUB message suppression helper is a host-side configuration tool. Apply the equivalent `/etc/grub.d/10_linux` policy in the ISO build image before generating the ISO's GRUB configuration; do not edit the generated `grub.cfg` by hand.
