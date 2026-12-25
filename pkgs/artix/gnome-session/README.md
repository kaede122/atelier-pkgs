# gnome-session

Port Artix Linux dari upstream
[`gnome-session`](https://gitlab.gnome.org/GNOME/gnome-session) 51.0;
versi paket `51.0-2`. Paket memakai `libelogind` dan tidak memasang unit
systemd.

## Adaptasi runit

- `systemd-optional.patch` menambahkan opsi `-Dsystemd=false`, memilih
  `libelogind` bila libsystemd tidak dibangun, dan menonaktifkan unit serta
  helper khusus systemd. Patch `autostart-condition.patch` memulihkan evaluasi
  `AutostartCondition` pada sesi tanpa generator systemd.
- Worker sesi untuk konfigurasi tanpa systemd dipasang sebagai
  `/usr/lib/gnome-session-init-worker`; semua helper yang dipanggilnya berada
  di `/usr/lib`, mengikuti `artix-meson` (`--libexecdir lib`).
- `gnome-login` dipasang ke `/usr/lib/gnome-session/sessions`; file ini
  menyediakan daftar komponen greeter GDM.
- Wrapper D-Bus dipasang di `/usr/lib/gnome-session/` dan dipakai oleh entry
  Wayland agar sesi mendapat bus bila display manager belum menyediakannya.
- Dependency paket mengikuti Artix dan mencakup `bash`, `dbus`,
  `gnome-settings-daemon`, serta `util-linux` untuk worker; tidak bergantung
  pada paket portal desktop.

Build lokal `gnome-session 51.0-2` berhasil dengan `makepkg --nodeps --nocheck`.
Pemeriksaan `pacman -Qip`/`-Qlp` mengonfirmasi worker, wrapper, dan daftar
komponen greeter terpasang di lokasi yang diharapkan; entry Wayland memakai
wrapper D-Bus. Tes `check()` dan pengujian login/compositor di VM belum
dilakukan.
