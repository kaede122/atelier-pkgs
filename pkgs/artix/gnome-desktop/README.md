# gnome-desktop

Port Artix Linux dari upstream
[`gnome-desktop`](https://gitlab.gnome.org/GNOME/gnome-desktop) 51.0;
versi paket `1:51.0-2`. Paket mempertahankan split Arch/Artix:
`gnome-desktop-common`, `gnome-desktop`, `gnome-desktop-4`, dan
`gnome-desktop-docs`.

## Penyesuaian runit + elogind

- Memakai `-Dsystemd=disabled`; library elogind tetap tersedia untuk integrasi
  logind.
- Opsi `udev` dan `qr` dibiarkan mengikuti default `auto`. Wrapper `artix-meson`
  mengaktifkan fitur auto, dan dependency `udev`/`libudev`, `gtk4`, serta
  subproject QR yang disediakan lokal memenuhi kebutuhan build.
- Mempertahankan subproject QR-Code-generator pada commit yang dipatok dan
  symlink `qrcodegen` yang diperlukan Meson.
- Tidak ada patch lokal karena source 51.0 sudah dapat dikonfigurasi dengan
  opsi Artix tersebut.

Build lokal keempat split package berhasil dengan
`makepkg --nodeps --nocheck`; metadata dan daftar file diperiksa dengan
`pacman -Qip`/`-Qlp`. Tes `check()` dan pengujian instalasi pada target belum
dilakukan.
