# atelier-sddm

Paket Artix Linux `atelier-sddm` untuk Atelier, diambil dari upstream
<https://github.com/sddm/sddm> tag `v0.21.0`. Versi paket Atelier: `0.21.0-8`.

## Nama paket

Nama paket sengaja diubah dari `sddm` menjadi `atelier-sddm` agar tidak
berbagi nama dan metadata dengan paket resmi `sddm` dari repository
`galaxy`/`extra`. Direktori source upstream tetap `sddm` melalui variabel
`_pkgname=sddm`.

Metadata penggantian paket:

- `provides=("sddm=$pkgver" display-manager)`: memenuhi dependensi paket
  resmi yang masih meminta nama `sddm` (misalnya `sddm-runit`, `sddm-openrc`,
  `sddm-dinit`, `sddm-s6`, `sddm-kcm`, dan `artix-sddm-theme`) serta virtual
  `display-manager`.
- `conflicts=(sddm)` dan `replaces=(sddm)`: mencegah kedua paket terpasang
  bersamaan dan mengganti paket resmi saat `pacman -Syu` bila repository
  Atelier diaktifkan.
- Path internal tetap sama (`/usr/bin/sddm`, `/etc/runit/sv/sddm`,
  `/usr/share/sddm/`, `/etc/sddm.conf.d/`) karena hanya nama paket yang
  berubah. Daftar paket ISO/Calamares harus memakai `atelier-sddm`.

## Alasan modifikasi

Paket Artix/upstream menarik `x11win-server` (penyedia `/usr/bin/X`,
`xorg-server`) dan `xorg-xauth` sebagai dependensi wajib. Keduanya hanya
dibutuhkan oleh jalur X11/legacy, sedangkan SDDM dapat menjalankan greeter dan
sesi Wayland tanpa Xorg server. Untuk sistem Wayland-only seperti edisi
Atelier Plasma, dependensi tersebut membuat Xorg ikut terpasang tanpa dipakai.

## Perubahan dari paket Artix 0.21.0-7

- Mengubah nama paket menjadi `atelier-sddm` dengan `_pkgname=sddm`,
  `provides=("sddm=$pkgver" display-manager)`, `conflicts=(sddm)`, dan
  `replaces=(sddm)`.
- Menambah patch lokal `0001-default-to-wayland-greeter.patch`:
  - default `[General] DisplayServer` diubah dari `x11` menjadi `wayland`;
  - nilai default pada manual `sddm.conf(5)` disesuaikan menjadi `wayland`.
- Memindahkan `x11win-server` dan `xorg-xauth` dari `depends` ke `optdepends`.
  `x11win-server` diperlukan untuk greeter/sesi X11; `xorg-xauth` tidak
  dipanggil langsung oleh SDDM (SDDM menulis file auth melalui `libxau`) dan
  disediakan sebagai utilitas X11 legacy opsional.
- Menambah `weston` ke `depends`. Patch menggunakan compositor default upstream
  untuk greeter Wayland, `weston --shell=kiosk`, sehingga sddm tetap memiliki
  compositor yang terjamin tanpa Xorg server.
- Menambah `check()` pada PKGBUILD yang memverifikasi
  `sddm --example-config` menghasilkan `DisplayServer=wayland`.
- `pkgrel` dinaikkan dari `7` menjadi `8`; checksum patch dan `.SRCINFO`
  diperbarui. `.artixlinux/` juga disinkronkan dengan metadata lokal.

`libxau` dan `libxcb` tetap dipertahankan di `depends` karena binary SDDM
(`sddm`, `sddm-helper`, helper X11, dan greeter) menautkannya langsung. Keduanya
adalah pustaka klien X11, bukan Xorg server, dan tetap ditarik secara transitif
oleh `qt6-base`/`weston`. `xorgproto` dan pustaka klien X11 lain juga masih
muncul dalam closure `qt6-base`/`weston`; yang dihilangkan adalah Xorg server
(`x11win-server`/`xorg-server`), `xorg-xauth`, dan dependensi X11 wajib SDDM.

## Perilaku runtime

- Default baru: greeter berjalan di Wayland dengan Weston kiosk shell, lalu
  sesi Wayland dijalankan dari greeter. `/usr/bin/X` tidak dipanggil.
- Mode X11 tetap tersedia secara opsional: pasang `x11win-server` dan
  `xorg-xauth`, lalu set `DisplayServer=x11` (atau `x11-user`) di
  `/etc/sddm.conf.d/`.
- Untuk Plasma/KWin, Atelier dapat memakai `kwin_wayland` dengan
  `layer-shell-qt` (opsional, tidak ditarik oleh paket ini):

  ```ini
  [General]
  DisplayServer=wayland
  GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell

  [Wayland]
  CompositorCommand=kwin_wayland --drm --no-lockscreen --no-global-shortcuts --locale1
  ```

## Verifikasi

Dibangun di salinan sementara `/tmp/opencode` dengan `makepkg --nodeps` (Qt5
dan dependensi build lain disediakan melalui overlay sandbox) pada 19 Desember
2026:

- `bash -n PKGBUILD` dan `makepkg --printsrcinfo` lolos setelah rename paket;
  `.SRCINFO` dan `.SRCINFO.atelier` identik.
- Build, `check()`, dan packaging `atelier-sddm 0.21.0-8` berhasil dari
  direktori `pkgs/artix/atelier-sddm`.
- `pacman -Qip` paket hasil build memuat `Provides` `sddm=0.21.0` dan
  `display-manager`, `Conflicts With`/`Replaces` `sddm`, serta `Depends On`
  yang berisi `weston` tanpa `x11win-server`/`xorg-xauth`; keduanya hanya ada
  di `Optional Deps`.
- `/usr/lib/sddm/sddm.conf.d/default.conf` hasil paket memuat
  `DisplayServer=wayland` dan `CompositorCommand=weston --shell=kiosk`.
- `ldd` binary utama tidak menunjukkan ketergantungan pada server Xorg;
  `libXau.so.6`/`libxcb` yang terlihat adalah pustaka klien.
- Uji asap Wayland: Weston 15.0.1 `--shell=kiosk` headless berhasil dimuat dan
  `sddm-greeter-qt6 --test-mode` dengan tema Atelier berjalan di atasnya
  (1920x1080) tanpa error QML. Uji login grafis penuh tetap memerlukan VM/seat
  nyata.
- Closure dependensi `weston` tidak memuat `xorg-server`, `x11win-server`,
  `xorg-xauth`, `xorg-xinit`, `xorg-xhost`, atau `xorg-xwayland` (xwayland hanya
  opsional).
