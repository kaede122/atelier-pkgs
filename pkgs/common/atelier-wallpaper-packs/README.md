# atelier-wallpaper-packs

Koleksi wallpaper Atelier dengan kategori `Anime`, `Branding`, dan `Nature`.

Payload gambar berasal dari `atelier-os/atelier-wallpapers` dan dipaketkan secara
offline dari berkas yang sudah tersedia di direktori paket.

## Isi paket

Template dipasang di:

```text
/usr/share/atelier/configs/wallpaper-packs/Pictures/atelier-wallpaper-packs/
├── Anime/
├── Branding/
└── Nature/
```

Target penggunaan di direktori pengguna adalah:

```text
~/Pictures/atelier-wallpaper-packs/
```

## Pemasangan manual ke direktori pengguna

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang.
Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/wallpaper-packs/ -type f
cp -a /usr/share/atelier/configs/wallpaper-packs/. "$HOME/"
```

Setelah disalin, wallpaper tersedia di `~/Pictures/atelier-wallpaper-packs/`.
Path tersebut sesuai dengan pengaturan wallpaper Noctalia pada
`atelier-config-noctalia` (`~/Pictures/atelier-wallpaper-packs/Anime`).

## Catatan

- `PKGBUILD` tidak mengunduh aset; seluruh gambar dipaketkan dari direktori lokal.
- Skrip `wallpaper-init`, `wallpaper-random`, `wallpaper-select`, dan `wallpaper-set` dari `atelier-config-scripts` membaca koleksi secara rekursif dari `~/Pictures/atelier-wallpaper-packs/`. Sebelum template disalin, skrip memakai salinan baca-saja di `/usr/share/atelier/configs/wallpaper-packs/Pictures/atelier-wallpaper-packs/`. Wallpaper aktif ditandai symlink `~/Pictures/atelier-wallpaper-packs/.current`.
- `README.md` dan `LICENSE` dipasang ke `/usr/share/doc/atelier-wallpaper-packs/`
  dan `/usr/share/licenses/atelier-wallpaper-packs/`.
