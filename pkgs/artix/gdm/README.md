# gdm

Port Artix Linux dari upstream
[`gdm`](https://gitlab.gnome.org/GNOME/gdm) 51.2; versi paket `51.2-2`.
Split `gdm` dan `libgdm` dipertahankan. Targetnya Artix runit + elogind,
tanpa unit systemd dan tanpa service runit yang dibundel oleh paket ini.

## Integrasi Artix

- Memakai `-Dlogind-provider=elogind`, mematikan journal systemd dan kedua
  jenis unit systemd. GDM tidak bergantung pada `gdm-runit`/`elogind-runit`
  agar tidak membentuk dependency cycle.
- `gdm-runit` resmi tetap menjadi pemilik service
  `/etc/runit/sv/gdm/run`; service itu dapat mengandalkan binary yang dipasang
  paket ini. Setelah memasang `gdm-runit`, aktifkan dengan
  `ln -s /etc/runit/sv/gdm /run/runit/service/`; hentikan dengan
  `sv down /run/runit/service/gdm` dan nonaktifkan dengan menghapus symlink
  service tersebut.
- `-Dpam-services-dir=/etc/pam.d` memperbaiki lokasi template PAM yang pada
  paket Artix 51.2-1 terpasang keliru di `/usr/lib/pam.d`. Bila
  `pam_elogind.so` tersedia, baris `pam_systemd.so` duplikat dibuang; fallback
  mengganti namanya dengan modul elogind.
- Akun/grup dideklarasikan melalui `gdm.sysusers`, direktori runtime dan data
  melalui `gdm.tmpfiles`. Hook `esysusers`/`etmpfiles` Artix memproses file
  tersebut. Akun greeter memakai home dinamis `/run/gdm/home/gdm-greeter`.
- Override schema Artix mematikan smartcard default dan menetapkan logo
  Artix. Skema dan library GDM masuk split `libgdm`.
- Patch GDM membawa kembali environment greeter langsung ke sesi ketika
  `systemd --user` tidak ada. Patch upstream Artix untuk SSH agent juga
  dipertahankan.
- Tidak menambahkan workaround GCC yang sudah ada di upstream 51.2, maupun
  patch elogind lama yang tidak diperlukan oleh API elogind 257.

Path home GDM lama seperti `/var/gdm` dan `/var/lib/gdm/greeter` tidak
ditambahkan; GDM 51 menggunakan home greeter dinamis di `/run`. Dependency
`audit` dan makedep `plymouth` mengikuti perilaku/build Artix. Build paket,
pengujian instalasi, dan uji login pada VM target belum dilakukan.

Build lokal `gdm` dan `libgdm` berhasil pada 25 Desember 2026 memakai
`makepkg --nodeps --nocheck`; pemeriksaan `pacman -Qip`/`-Qlp` memastikan
split library, PAM di `/etc/pam.d`, file sysusers/tmpfiles, dan tidak adanya
unit systemd atau service runit di paket GDM. Tes `check()` sengaja belum
dijalankan.
