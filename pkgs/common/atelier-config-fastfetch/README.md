# atelier-config-fastfetch

Template profil Fastfetch Atelier dengan layout dan warna Atelier. Profil biasa
memakai logo ASCII bawaan Artix (`artix`), sedangkan kartu sambutan Kitty/Ghostty
tetap memakai `welcome.png`.

Routing profil di shell (`atelier-config-shell` untuk Bash, `atelier-config-zsh`
untuk Zsh, dan `atelier-config-fish` untuk Fish) merujuk berkas di
`${XDG_CONFIG_HOME:-~/.config}/fastfetch/`.

## Isi paket

- `config-ascii.jsonc` — profil untuk Konsole, Alacritty, TTY, dan terminal
  selain Kitty/Ghostty; memakai logo builtin Artix.
- `config-kitty.jsonc` — profil penuh Kitty dengan logo builtin Artix.
- `config-ghostty.jsonc` — profil penuh Ghostty dengan logo builtin Artix.
- `welcome-kitty.jsonc`, `welcome-ghostty.jsonc` — kartu sambutan otomatis
  dengan `welcome.png`.
- `welcome.png` — aset kartu sambutan.

Template dipasang di:

```text
/usr/share/atelier/configs/fastfetch/.config/fastfetch/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang.
Salin template secara manual setelah meninjau isinya dan membackup file yang sudah ada:

```bash
find /usr/share/atelier/configs/fastfetch/ -type f
cp -a /usr/share/atelier/configs/fastfetch/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia. Setelah disalin, profil berada di
> `~/.config/fastfetch/` dan dipakai oleh routing Fastfetch di ketiga shell.

## Perilaku shell

- `fastfetch` di Kitty memakai `config-kitty.jsonc` (logo builtin Artix).
- `fastfetch` di Ghostty memakai `config-ghostty.jsonc` (logo builtin Artix).
- `fastfetch` di terminal lain/TTY memakai `config-ascii.jsonc` (logo builtin
  Artix; tidak ada profil `config-tty.jsonc` atau berkas `fetch-ascii-*.txt`).
- Startup otomatis di Bash, Zsh, dan Fish memakai
  `welcome-kitty.jsonc`/`welcome-ghostty.jsonc` (`welcome.png`) di Kitty/Ghostty,
  dan `config-ascii.jsonc` di terminal lain/TTY. Set
  `ATELIER_FASTFETCH_DISABLE=1` untuk menonaktifkan tampilan otomatis.

Branding Atelier berupa `Myne-Workshop-Crest.png` disediakan terpisah oleh
`atelier-config-neofetch` dan dipanggil dengan perintah `neo`/`neofetch` (hanya
di Kitty/Ghostty; terminal lain ditolak dengan pesan
`command not found except using Kitty/Ghostty.`).

## Komponen terkait

Dependensi wajib: `fastfetch`.

## Lisensi

Metadata memakai `license=('custom')` karena berkas sumber tidak menyertakan
`LICENSE` upstream. Audit provenance/lisensi sebelum paket dipublikasikan di kanal
produksi.
