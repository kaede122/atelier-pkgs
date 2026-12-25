# atelier-config-neofetch

Template profil Neofetch Atelier untuk Kitty dan Ghostty dengan branding
`Myne-Workshop-Crest.png`. Neofetch memakai config berformat shell/Bash, bukan
JSONC seperti Fastfetch.

Profil ini dipanggil melalui perintah `neo` dan `neofetch` di shell
(`atelier-config-shell` untuk Bash, `atelier-config-zsh` untuk Zsh, dan
`atelier-config-fish` untuk Fish). Keduanya hanya dapat dijalankan di terminal
Kitty atau Ghostty; terminal lain/TTY menolak dengan pesan
`command not found except using Kitty/Ghostty.` dan tidak menjalankan Neofetch.

## Isi paket

- `config-kitty.conf` — profil Neofetch untuk Kitty dengan backend gambar
  `kitty`, `crop_mode="none"`, dan `Myne-Workshop-Crest.png` utuh.
- `config-ghostty.conf` — profil Neofetch untuk Ghostty dengan backend gambar
  `kitty` (Kitty Graphics Protocol), `crop_mode="none"`, dan
  `Myne-Workshop-Crest.png` utuh.
- `Myne-Workshop-Crest.png` — crest branding Atelier.

Template dipasang di:

```text
/usr/share/atelier/configs/neofetch/.config/neofetch/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang.
Salin template secara manual setelah meninjau isinya dan membackup file yang sudah ada:

```bash
find /usr/share/atelier/configs/neofetch/ -type f
cp -a /usr/share/atelier/configs/neofetch/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia. Setelah disalin, profil berada di
> `~/.config/neofetch/` (atau `$XDG_CONFIG_HOME/neofetch/`) dan dipanggil oleh
> fungsi `neo`/`neofetch` di ketiga shell.

## Perilaku shell

- `neo` dan `neofetch` di Kitty menjalankan
  `neofetch --config ~/.config/neofetch/config-kitty.conf`.
- `neo` dan `neofetch` di Ghostty menjalankan
  `neofetch --config ~/.config/neofetch/config-ghostty.conf`.
- `neo` dan `neofetch` di terminal lain/TTY menolak dengan pesan
  `command not found except using Kitty/Ghostty.` dan tidak menjalankan
  Neofetch. Di Kitty/Ghostty, argumen tambahan seperti `--stdout` tetap
  diteruskan.
- Backend `kitty` membutuhkan executable `kitty +kitten icat` dan ImageMagick
  (`convert`). Tanpa itu Neofetch dapat beralih ke ASCII Artix bawaan.

## Tampilan

- Crest ditampilkan dengan `crop_mode="none"` sehingga `icat --place` hanya
  menskalakan gambar agar muat tanpa memotong sisi kiri/kanan.
- Tata letak mengikuti Fastfetch Atelier: judul dan garis bawah, seksi
  `SYSTEM`, `DESKTOP`, dan `HARDWARE` dengan bingkai `╭─[ ... ]`/`╰───`, label
  `│ OS`, `│ KERNEL`, `│ PKGS`, dan seterusnya, pemisah ` ........ `, warna
  truecolor yang sama, serta baris bulatan palet di bagian akhir.
- Kolom label berlebar tetap sehingga pemisah ` ........ ` dan seluruh nilai
  baris sejajar dalam satu kolom vertikal.
- Nilai diambil dari getter Neofetch. `DISPLAY` memakai `resolution`, sedangkan
  `SWAP` dibaca dari `/proc/meminfo` karena Neofetch tidak memiliki getter swap
  bawaan. Pemisahan `iGPU`/`dGPU` tidak dipaksakan; GPU ditampilkan pada baris
  `│ GPU`.
- Seksi yang tidak memiliki data tidak mencetak header/footer kosong.

## Komponen terkait

- `neofetch` (wajib, `depends`)
- `kitty` (opsional, backend gambar `kitty +kitten icat` dan terminal Kitty)
- `imagemagick` (opsional, `convert` yang dibutuhkan mode gambar Neofetch)
- `atelier-config-shell`, `atelier-config-zsh`, `atelier-config-fish` (routing
  perintah `neo`/`neofetch`)

## Lisensi

Metadata memakai `license=('custom')` karena paket hanya menyertakan config dan
aset crest Atelier tanpa berkas `LICENSE` upstream. Neofetch sendiri berlisensi
MIT. Audit provenance/lisensi aset sebelum paket dipublikasikan di kanal
produksi.
