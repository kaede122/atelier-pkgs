# atelier-config-fish

Template konfigurasi Fish dari **Nuroneko 1.1.1**, dipisahkan dari paket `atelier-config-shell`.

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-fish`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/fish/conf.d/`: `alias.fish`, `env.fish`, `fzf.fish`, `keybinds.fish`, `mise.fish`, `nvm.fish`, `pokemon.fish`
- `.config/fish/functions/`: `avenv.fish`, `extract.fish`, `fzf_configure_bindings.fish`, `in.fish`, `mkcd.fish`, `mkfile.fish`, `note.fish`, `nping.fish`, `nvm.fish`, `timer.fish`, `up.fish`, `wget.fish`, `yazi.fish`
- `.config/fish/config.fish`
- `.config/fish/fish_plugins`

Template dipasang di:

```text
/usr/share/atelier/configs/fish/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/fish/ -type f
cp -a /usr/share/atelier/configs/fish/. "$HOME/"
```

> **Peringatan:** backup `~/.config/fish` lama sebelum menyalin. Helper `atelier-config-apply` belum tersedia.

## Komponen terkait

- `fish` (wajib, `depends`)
- Opsional: `fisher`, `fzf`, `fd`, `eza`, `bat`, `zoxide`, `mise`, `pokemon-colorscripts`, `yazi`, `tldr`, `btop`, `procs`, `dust`, `curlie`, `gping`, `ripdrag`, `fastfetch`, `neofetch`, `nvim`, `micro`, dan `kitty` (alias `ssh` memakai `kitty +kitten ssh`).

Komponen opsional di atas tercantum sebagai `optdepends` di PKGBUILD; pasang hanya yang diinginkan dan audit ketersediaannya di repo target sebelum promosi.

## Catatan

- `starship` sengaja dihapus dari template ini (tidak ada `starship.fish` maupun `starship.toml`).
- `nvm-conf.fish` dan `nvm-func.fish` adalah nama sumber hasil flatten `makepkg`; keduanya dipasang ke `conf.d/nvm.fish` dan `functions/nvm.fish`.
- Alias Fish memakai `pacman` dan perintah umum lain; AUR helper tetap opsional.
- `config.fish` memuat routing profil Fastfetch (`fastfetch`/`fast`) serta tampilan otomatis (welcome card di Kitty/Ghostty, ASCII Artix di terminal lain/TTY; `ATELIER_FASTFETCH_DISABLE=1` untuk menonaktifkan) dan perintah `neo`/`neofetch` untuk Neofetch dengan crest Atelier (hanya Kitty/Ghostty; terminal lain menolak dengan pesan `command not found except using Kitty/Ghostty.`). Berkas ini juga menyediakan hook generik yang memuat `/usr/share/atelier/fish.d/*.fish` lalu `~/.config/atelier/fish.d/*.fish` (atau `$XDG_CONFIG_HOME/atelier/fish.d`). Tidak ada pembungkus Runit maupun konfigurasi penyimpanan pribadi di paket common ini; di Artix Runit pembungkus `systemctl`/`journalctl` untuk Fish disediakan oleh paket `atelier-config-runit-shell`.
- Tidak ada penulisan ke `$HOME` saat pemasangan paket.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-fish/LICENSE`.
