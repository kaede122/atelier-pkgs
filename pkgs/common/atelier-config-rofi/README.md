# atelier-config-rofi

Template tema dan konfigurasi Rofi dari Nuroneko 1.1.1 (launcher, clipboard, emoji, keybinds, pemilih wallpaper).

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-rofi`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/rofi/config.rasi`
- `.config/rofi/themes/clipboard.rasi`, `emoji.rasi`, `keybinds.rasi`, `selecting.rasi`, `theme.rasi`

Template dipasang di:

```text
/usr/share/atelier/configs/rofi/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/rofi/ -type f
cp -a /usr/share/atelier/configs/rofi/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

## Komponen terkait

Komponen terkait: `rofi`, `rofimoji` (opsional, untuk mode emoji), `cliphist` + `wl-clipboard` (clipboard), serta skrip `cliphist.sh`, `emoji`, `keybinds`, `wallpaper-select` dari `atelier-config-scripts`.

## Catatan

- Tema merujuk path `~/.config/rofi/themes/...`; pastikan seluruh isi template disalin ke `$HOME`.
- Tema dan skrip tidak menulis ke `$HOME` selama pemasangan paket.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-rofi/LICENSE`.
