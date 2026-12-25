# atelier-config-terminal-tools

Template konfigurasi aplikasi terminal dan editor dari Nuroneko 1.1.1: btop, cava, yazi, dan Neovim (LazyVim).

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-terminal-tools`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/btop/btop.conf`, `.config/btop/themes/catppuccin_mocha.theme`
- `.config/cava/config`, `config-waybar`, `themes/solarized_dark`, `themes/tricolor`
- `.config/yazi/yazi.toml`, `keymap.toml`
- `.config/nvim/`: `init.lua`, `lazy-lock.json`, `lazyvim.json`, `.neoconf.json`, `stylua.toml`, `lua/config/*.lua`, `lua/plugins/*.lua`

Template dipasang di:

```text
/usr/share/atelier/configs/terminal-tools/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/terminal-tools/ -type f
cp -a /usr/share/atelier/configs/terminal-tools/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

## Komponen terkait

Komponen terkait: `btop`, `cava`, `yazi`, `neovim`. Konfigurasi Neovim memakai LazyVim; plugin diunduh saat runtime oleh `lazy.nvim` dan tidak dipaketkan. `cava/config-waybar` dipakai `cavbar.sh` dari paket skrip.

## Catatan

- `lazy-lock.json` mengunci versi plugin Neovim upstream; pembaruan plugin membutuhkan akses jaringan.
- Tidak ada penulisan ke `$HOME` saat pemasangan paket.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-terminal-tools/LICENSE`.
