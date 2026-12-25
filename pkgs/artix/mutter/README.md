# mutter

Port Artix Linux dari upstream
[`mutter`](https://gitlab.gnome.org/GNOME/mutter) 51.2; versi paket
`51.2-3`. Split package dipertahankan: `mutter`, `mutter-devkit`, dan
`mutter-docs`. Paket utama menyediakan `libmutter-51.so`.

## Penyesuaian

- Build tetap menggunakan opsi Artix/Arch upstream; systemd tidak diminta,
  sedangkan runtime logind disediakan oleh `libelogind`.
- Subproject gvdb dipatok pada commit yang digunakan paket dasar Artix dan
  dipasok melalui `MESON_PACKAGE_CACHE_DIR`.
- `sysprof` tetap menjadi makedep dan `libsysprof-capture` tetap dependency
  runtime: profiler yang dibangun memakai `sysprof-capture-4` dan komponen
  tersebut memerlukan library Sysprof.
- Tidak menambahkan override profiler/Xwayland atau workaround file pasca
  instalasi dari port Void. Paket Artix sudah memasang completion `gdctl` di
  lokasi standar; perubahan lain menunggu bukti dari build target.

Build lokal ketiga split package berhasil dengan `makepkg --nodeps --nocheck`;
metadata dan daftar file diperiksa dengan `pacman -Qip`/`-Qlp`. Build
menemukan integrasi elogind dan tidak meminta libsystemd. Tes `check()` serta
uji compositor di VM Artix belum dilakukan.
