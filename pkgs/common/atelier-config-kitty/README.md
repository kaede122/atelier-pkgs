# atelier-config-kitty

Template konfigurasi terminal Kitty dan tema Aiko dari Nuroneko 1.1.1.

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-kitty`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/kitty/kitty.conf`
- `.config/kitty/themes/aiko.conf`
- `.config/kitty/icon.icns` (ikon macOS dari upstream)

Template dipasang di:

```text
/usr/share/atelier/configs/kitty/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/kitty/ -type f
cp -a /usr/share/atelier/configs/kitty/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

## Komponen terkait

Komponen terkait: `kitty`, `fastfetch` (opsional), `fish`/`zsh` dari paket shell (opsional).

## Catatan

- `icon.icns` adalah aset ikon macOS upstream; provenance aset perlu dicek sebelum publikasi produksi.
- Nilai `font_family` di `kitty.conf` membutuhkan font yang disebut upstream (periksa daftar paket/font Anda).
- Tidak ada penulisan ke `$HOME` saat pemasangan paket.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-kitty/LICENSE`.
