# pahole

Resep `pahole` 1:1.32-3 untuk kanal `atelier-artix`, diambil dari
`CachyOS/CachyOS-PKGBUILDS` (snapshot commit `1e7b8c362daf65e3b03865dc69e01d6a01b4b4a2`,
direktori `pahole/`).

Paket ini diperlukan oleh `linux-cachyos` dengan Clang LTO: pin
`pahole>=1:1.32-2` pada `depends` headers dan `makedepends` kernel mengacu
pada patch yang belum ada di paket Artix `pahole 1:1.32-1.1`.

## Patch

- `0001-CMakeLists.txt-Install-ostra.py-into-Python3_SITELIB.patch` —
  penempatan `ostra.py` ke `Python3_SITELIB` (patch Arch Linux).
- `0002-dwarf_loader-Take-the-merged-CU-language-from-a-CU-t.patch` dan
  `0003-dwarf_loader-Load-types-that-kept-CUs-use-from-exclu.patch` —
  memperbaiki `--lang_exclude` pada merged LTO CU, dipakai untuk membuat BTF
  modul Rust dengan Clang LTO + `DEBUG_INFO_BTF_MODULES`.
- `0004-btf_encoder-Keep-the-source-prototype-of-kfuncs.patch` — menjaga
  prototipe kfunc saat GCC menaruh argumen setelah prologue.

## Status

- `.SRCINFO` cocok dengan `makepkg --printsrcinfo`.
- Source VCS `libbpf` dipin ke commit `dd92bef7f6c7a00bb0312554119b6d9cf38e4f32`
  (submodule `lib/bpf` yang tercatat pada pahole v1.32); source `pahole`
  memakai tag `v1.32` bertanda tangan yang terverifikasi dengan kunci Arnaldo
  Carvalho de Melo.
- Build kernel `linux-cachyos` 7.3.9-1 (Clang thin LTO) dan
  `linux-cachyos-lts` 6.18.68-1 (GCC) telah diuji dengan binary pahole
  1:1.32-3 hasil ekstrak paket CachyOS yang memuat patch yang sama
  (`0002`/`0003`); keduanya berhasil menghasilkan BTF `vmlinux` dan BTF modul
  dengan `DEBUG_INFO_BTF_MODULES=y`.
- Build penuh `makepkg` di host Artix berhasil menghasilkan paket `pahole` dan
  `ostra-cg` `1:1.32-3`:
  - signature tag `v1.32` terverifikasi, keempat patch diterapkan bersih;
  - `ctest` berjalan tetapi tidak menemukan test yang terdaftar di CMake;
  - uji manual lolos: `pahole --version` = `v1.32`, `pahole -F btf -C
    task_struct /sys/kernel/btf/vmlinux` membaca BTF kernel yang sedang
    berjalan, serta `tests/lang_exclude_merged_cu.sh` dan
    `tests/lang_exclude_lto_refs.sh` (ditambahkan patch `0002`/`0003`) lulus;
  - `ostra-cg` dapat diimpor dan menampilkan usage.
- Pada uji instalasi host Artix sebelumnya, paket prebuilt CachyOS
  `pahole 1:1.32-3` (tanpa signature) dipakai untuk memenuhi pin
  `pahole>=1:1.32-2` pada headers; paket prebuilt itu hanya untuk verifikasi
  lokal dan bukan artefak rilis.
- Paket hasil build (`pahole` dan `ostra-cg` 1:1.32-3) disalin ke
  `atelier-repo/artix/x86_64/` dan checksum-nya dicatat di `SHA256SUMS` repo
  tersebut.
- Paket hasil build belum ditandatangani dan belum dipasang menggantikan
  `pahole` CachyOS yang sedang terpasang di host uji.
