# atelier-xdg-desktop-portal-gnome

Paket Artix Linux `atelier-xdg-desktop-portal-gnome` untuk Atelier, diambil dari
upstream <https://gitlab.gnome.org/GNOME/xdg-desktop-portal-gnome> tag `51.0`
(commit `99446c9c9d8197ac4651c5a8e1ee9eb771e1e120`), dengan subproject
`libgxdp` pada commit `df896e3412b749947bc6f62a91a1aac8e6b6d19b`.
Versi paket Atelier: `51.0-3`.

## Nama paket

Nama paket diubah dari `xdg-desktop-portal-gnome` menjadi
`atelier-xdg-desktop-portal-gnome` agar tidak berbagi nama dan metadata dengan
paket resmi dari repository `galaxy`/`extra`. Direktori source upstream tetap
`xdg-desktop-portal-gnome` melalui variabel `_pkgname`.

Metadata penggantian paket:

- `provides=("xdg-desktop-portal-gnome=$pkgver" xdg-desktop-portal-impl)`:
  memenuhi dependensi yang masih meminta nama `xdg-desktop-portal-gnome`
  (misalnya `gnome-session`) dan virtual `xdg-desktop-portal-impl` (dipakai
  `niri`, `lutris`, dan lainnya).
- `conflicts=(xdg-desktop-portal-gnome)` dan
  `replaces=(xdg-desktop-portal-gnome)`: mencegah kedua paket terpasang
  bersamaan dan mengganti paket resmi saat `pacman -Syu` bila repository
  Atelier diaktifkan.
- `groups=(gnome)` dihapus agar paket Atelier tidak dianggap bagian dari grup
  `gnome` resmi yang juga menarik `xdg-desktop-portal-gnome` dari
  `galaxy`/`extra`.
- Path internal tetap sama: binary `/usr/lib/xdg-desktop-portal-gnome`, portal
  `/usr/share/xdg-desktop-portal/portals/gnome.portal`, dan nama D-Bus
  `org.freedesktop.impl.portal.desktop.gnome`. Daftar paket ISO/Calamares harus
  memakai `atelier-xdg-desktop-portal-gnome`.

## Alasan modifikasi

Paket Artix/upstream `51.0-2` menarik `nautilus` sebagai dependensi wajib.
Audit source menunjukkan Nautilus hanya dipakai oleh `src/filechooser.c`
sebagai delegasi D-Bus (`org.gnome.Nautilus`) untuk portal
`org.freedesktop.impl.portal.FileChooser`. Tidak ada binary, service, schema,
atau helper lain yang menautkan atau memanggil Nautilus.

Paket ini sudah menarik `xdg-desktop-portal-gtk` sebagai dependensi, dan backend
GTK tersebut menyediakan `org.freedesktop.impl.portal.FileChooser`. Karena itu
`nautilus` tidak perlu menjadi dependensi utama. Untuk profil Wayland-only
seperti rencana edisi Niri Atelier, ketergantungan ini juga menarik file manager
GNOME beserta dependensinya tanpa diperlukan.

## Perubahan dari paket Artix 51.0-2

- Mengubah nama paket menjadi `atelier-xdg-desktop-portal-gnome` dengan
  `_pkgname=xdg-desktop-portal-gnome`,
  `provides=("xdg-desktop-portal-gnome=$pkgver" xdg-desktop-portal-impl)`,
  `conflicts=(xdg-desktop-portal-gnome)`,
  `replaces=(xdg-desktop-portal-gnome)`, dan menghapus `groups=(gnome)`.
- Menambah patch lokal `0001-disable-nautilus-file-chooser.patch`:
  - menghapus `org.freedesktop.impl.portal.FileChooser` dari daftar
    `gnome_portal_interfaces` di `data/meson.build`;
  - mengeluarkan `filechooser.c` dari daftar source di `src/meson.build`;
  - menghapus include dan pemanggilan `file_chooser_init()` di
    `src/xdg-desktop-portal-gnome.c`.
- Menghapus `nautilus` dari `depends`. Nautilus tidak dipindahkan ke
  `optdepends` karena implementasi FileChooser yang memakainya dinonaktifkan;
  memasang Nautilus tidak akan mengaktifkan kembali portal tersebut.
- Menambah `check()` regresi: selain `meson test`, verifikasi bahwa
  `build/data/gnome.portal` tidak mengiklankan `FileChooser`, masih memiliki
  interface lain (misalnya `ScreenCast`), dan binary hasil build tidak memuat
  referensi `org.gnome.Nautilus`.
- `pkgrel` dinaikkan dari `2` menjadi `3`; checksum patch ditambahkan ke
  `b2sums`. `.SRCINFO`, `.SRCINFO.atelier`, dan metadata `.artixlinux/`
  disinkronkan.

Dependensi lain tidak diubah. `nautilus` tidak ditarik secara transitif oleh
`xdg-desktop-portal-gtk` atau dependensi paket ini yang lain.

## Perilaku runtime

- `org.freedesktop.impl.portal.FileChooser` dilayani oleh backend GTK
  (`gtk.portal`) yang sudah menjadi dependensi. Dialog pemilih file tetap
  tersedia melalui `xdg-desktop-portal`, tetapi tampil sebagai dialog GTK, bukan
  tampilan Nautilus tertanam milik GNOME.
- Portal lain yang disediakan backend GNOME tetap aktif: Access, Account,
  AppChooser, Background, Clipboard, DynamicLauncher, GlobalShortcuts,
  InputCapture, Lockdown, Notification, Print, RemoteDesktop, ScreenCast,
  Screenshot, Settings, Usb, dan Wallpaper.
- Nautilus tetap dapat dipasang pengguna sebagai file manager biasa, tetapi
  bukan dependensi paket ini dan tidak digunakan untuk FileChooser oleh build
  ini.
- Patch perlu ditinjau ulang saat upstream memperbarui `data/meson.build`,
  `src/meson.build`, atau `src/xdg-desktop-portal-gnome.c`. Tes regresi di
  `check()` akan gagal bila `FileChooser` kembali diiklankan atau binary kembali
  memuat referensi `org.gnome.Nautilus`.

## Verifikasi

Dibangun di salinan sementara `/tmp/opencode` dengan `makepkg --nodeps` dalam
sandbox overlay (menyediakan `glib2-devel`, `gnome-desktop-4`, dan
`gnome-desktop-common`) pada 19 Desember 2026:

- `bash -n PKGBUILD`, `makepkg --printsrcinfo`, dan diff `.SRCINFO` terhadap
  `.SRCINFO.atelier` lolos setelah rename paket.
- Build, `check()`, dan packaging `atelier-xdg-desktop-portal-gnome 51.0-3`
  berhasil dari direktori `pkgs/artix/atelier-xdg-desktop-portal-gnome`.
- `pacman -Qip` paket hasil build memuat `Provides` `xdg-desktop-portal-gnome`
  dan `xdg-desktop-portal-impl`, `Conflicts With`/`Replaces`
  `xdg-desktop-portal-gnome`, tidak ada `Groups`, serta `Depends On` tidak
  memuat `nautilus`; `nautilus` juga tidak muncul di `Optional Deps`.
- `usr/share/xdg-desktop-portal/portals/gnome.portal` hasil paket tidak memuat
  `org.freedesktop.impl.portal.FileChooser` dan tetap memuat 17 interface lain.
- `strings` binary `/usr/lib/xdg-desktop-portal-gnome` tidak memuat
  `org.gnome.Nautilus` maupun `FileChooser`; `ldd` tidak menunjukkan
  ketergantungan pada pustaka Nautilus.
- Uji runtime di sesi D-Bus dengan Weston 15.0.1 headless: backend GNOME hasil
  build mengekspor 14 interface statis (tanpa FileChooser;
  ScreenCast/RemoteDesktop/InputCapture memang didaftarkan dinamis saat layanan
  Mutter tersedia). `xdg-desktop-portal` 1.22.2 memilih `gtk.portal` untuk
  `org.freedesktop.impl.portal.FileChooser` dan `gnome.portal` untuk portal
  GNOME lainnya.
- Uji VM dengan sesi GNOME/Niri nyata dan dialog pemilih file interaktif belum
  dilakukan; verifikasi di atas dilakukan pada sesi headless.
