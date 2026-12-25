# gnome-settings-daemon

Port Artix Linux dari upstream
[`gnome-settings-daemon`](https://gitlab.gnome.org/GNOME/gnome-settings-daemon)
51.1; versi paket `51.1-2`.

## Penyesuaian

- Memakai `-Delogind=true -Dsystemd=false` untuk target runit + elogind.
- Menambahkan `-Dsystemd-units=false` secara eksplisit. Tanpanya, konfigurasi
  upstream dapat memasang unit user systemd meskipun dukungan systemd utama
  dimatikan.
- `CFLAGS+=" -UG_DISABLE_ASSERT"` mempertahankan pemeriksaan assertion yang
  diperlukan untuk build paket ini.
- Subproject `libgnome-volume-control` tetap dipakai dari source yang
  dipasok PKGBUILD, dan file konfigurasi Xwayland tetap dicatat dalam `backup`.

Tidak ada patch source tambahan. Build lokal `gnome-settings-daemon 51.1-2`
berhasil dengan `makepkg --nodeps --nocheck`; metadata dan daftar file
diperiksa dengan `pacman -Qip`/`-Qlp`. Tes `check()` serta uji sesi di Artix VM
belum dilakukan.
