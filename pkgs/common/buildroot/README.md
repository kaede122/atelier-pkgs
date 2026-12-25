# buildroot

Paket Buildroot `2026.11` untuk Atelier Workstation (`atelier-common`, `any`).
Paket memasang source tree Buildroot yang utuh dan sebuah wrapper agar
Buildroot dapat dijalankan out-of-tree dari `/usr/share/buildroot` yang
(read-only secara operasional).

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | Buildroot — https://buildroot.org |
| Rilis | `2026.11` (3 Desember 2026) |
| Tarball | https://buildroot.org/downloads/buildroot-2026.11.tar.xz |
| Berkas sumber | `buildroot-2026.11.tar.xz` |
| SHA-256 | `55ca95e9c864403ebd87e346110a68d8c079644e9922cd886872674e4797d616` |
| Lisensi | `GPL-2.0-or-later` (`COPYING` upstream: GPLv2 atau versi lebih baru) |
| Patch | Tidak ada; source tree dipasang apa adanya |

Verifikasi rilis: berkas `buildroot-2026.11.tar.xz.sign` dari upstream adalah
**PGP clearsigned digest** (berisi SHA-1 dan SHA-256), bukan detached
signature. Kunci publik rilis tersedia di
https://buildroot.org/~jacmet/pubkey.gpg. Nilai SHA-256 di `PKGBUILD`
( `55ca95e9...` ) cocok dengan digest pada berkas `.sign`.

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/share/buildroot/` | Source tree upstream `2026.11` (±71 MiB terpasang) |
| `/usr/bin/buildroot` | Wrapper Atelier (`buildroot-wrapper.sh`, SHA-256 `45dd4b4fd9a7174531589a5e2fddf67ab6ef1dc931215b99d289af161ddf0e42`) |
| `/usr/share/licenses/buildroot/COPYING` | Salinan lisensi upstream |

- `arch=('any')`, `options=('!strip' '!debug')` supaya source tree dan skrip
  upstream tidak diubah saat packaging.
- Tidak ada file di `/etc` atau direktori home pengguna.

## Pemakaian wrapper

```bash
buildroot menuconfig
buildroot
buildroot O=/srv/buildroot-output my_defconfig
BUILDROOT_OUTPUT=/srv/buildroot-output buildroot menuconfig
buildroot help
```

Perilaku wrapper:

- Argumen `O=<dir>` dikeluarkan dari daftar argumen dan diteruskan sebagai
  `O=<path-absolut>` ke Buildroot. Path relatif diresolusi terhadap direktori
  kerja saat ini (`realpath -m`); direktori dibuat bila belum ada.
- Tanpa `O=`, direktori output diambil dari `$BUILDROOT_OUTPUT`, lalu default
  `$PWD/output`.
- Wrapper menolak path output yang mengandung `@` karena Makefile Buildroot
  menolak `CANONICAL_O` dengan `@` (dapat menggagalkan `gcc`).
- Wrapper menetapkan `umask 0022`, sesuai syarat `REQ_UMASK=0022` di Makefile
  Buildroot.
- Jika `BR2_DL_DIR` belum diset, wrapper menetapkan `BR2_DL_DIR=$out/dl`.
  Tanpa ini, Buildroot akan mencoba memakai `$(TOPDIR)/dl` yang mengarah ke
  `/usr/share/buildroot/dl` (tidak dapat ditulis).
- Argumen lain diteruskan ke `make -C /usr/share/buildroot O="$out"`.

Jalankan sebagai pengguna biasa yang memiliki direktori output, bukan root.
Build yang mengambil paket upstream membutuhkan jaringan atau `BR2_DL_DIR`
yang sudah diisi (misalnya untuk build offline).

## Dependensi

Wajib (`depends`): `bash`, `bc`, `binutils`, `bzip2`, `cpio`, `coreutils`
(menyediakan `realpath`), `diffutils`, `file`, `findutils`, `gawk`, `gcc`,
`glibc`, `gzip`, `make`, `patch`, `perl`, `rsync`, `sed`, `tar`, `unzip`,
`wget`, `which`.

Opsional (`optdepends`):

- Antarmuka konfigurasi: `ncurses` (`menuconfig`), `qt5-base` (`xconfig`),
  `glib2` / `gtk2` / `libglade` (`gconfig`; `gtk2` dan `libglade` berasal dari
  BlackArch).
- Utilitas: `python`, `python-matplotlib`, `python-aiohttp`, `graphviz`.
- Dokumentasi: `asciidoc`, `w3m`, `dblatex`.
- Metode unduh: `git`, `mercurial`, `subversion`, `cvs`, `curl`, `openssh`.
- Kompresi: `xz`, `zstd` (jika tidak ada, Buildroot membangun host-xz/host-zstd
  sendiri).
- Paket Java: `jdk-openjdk`.

Audit dependensi (2026-12-18): seluruh `depends` dan `optdepends` di atas
ditemukan melalui `pacman -Si` pada repo target/BlackArch; tidak ada paket
hilang. `python-setuptools-protobuf` bukan dependensi paket ini.

## Validasi

- `bash -n` pada wrapper dan `makepkg --printsrcinfo` lolos.
- Simulasi `package()` (ekstrak tarball, salin source tree, pasang wrapper
  dan lisensi) lolos; checksum cocok dengan `.SRCINFO`.
- Belum ada build `makepkg` nyata di CachyOS/Artix dan belum ada uji
  `menuconfig`/build target. Paket masih ditunda.

## Catatan

- Paket hanya menyediakan source tree dan wrapper; tidak ada prebuilt
  toolchain, defconfig, atau configura `.config` yang dibawa.
- Output build, `.config`, dan cache unduhan berada di direktori pengguna dan
  tidak dihapus saat paket di-upgrade atau dilepas.
