# atelier-config-shell

Template lapisan shell dasar (dotfile home Bash, tmux, Xprofile, dan `.face`) dari **Nuroneko 1.1.1**.

Konfigurasi Fish dipisah ke paket `atelier-config-fish`, konfigurasi Zsh ke paket `atelier-config-zsh`, dan **Starship dihapus** dari ketiga paket.

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-shell`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.bashrc`, `.bash_profile`, `.bash_logout` (`.bashrc` mengikuti konfigurasi Atelier yang berjalan di host pengujian)
- `.xprofile`
- `.tmux.conf`
- `.face`

Template dipasang di:

```text
/usr/share/atelier/configs/shell/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/shell/ -type f
cp -a /usr/share/atelier/configs/shell/. "$HOME/"
```

> **Peringatan:** template ini berisi dotfile home (`.bashrc`, `.bash_profile`, `.xprofile`, dll). Backup konfigurasi lama sebelum menyalin. Helper `atelier-config-apply` belum tersedia.

## Komponen terkait

- `bash` (wajib, `depends`)
- `dbus` (`dbus-launch` di `.xprofile`)
- `fastfetch` (routing profil fastfetch di `.bashrc`)
- `neofetch` (perintah `neo`/`neofetch` untuk Kitty/Ghostty di `.bashrc`; terminal lain ditolak)
- `tmux` (`.tmux.conf`)
- `atelier-config-fish` dan `atelier-config-zsh` untuk konfigurasi shell lainnya
- `atelier-config-scripts` untuk skrip pengguna yang dipakai dari shell/bar

## Catatan

- `.bashrc` memuat routing profil Fastfetch (Kitty/Ghostty/terminal lain/TTY), tampilan otomatis Fastfetch dengan kartu sambutan di Kitty/Ghostty dan profil ASCII Artix di terminal lain/TTY (`ATELIER_FASTFETCH_DISABLE=1` untuk menonaktifkan), perintah `neo`/`neofetch` untuk Neofetch dengan crest Atelier (hanya Kitty/Ghostty; terminal lain menolak dengan pesan `command not found except using Kitty/Ghostty.`), penambahan `$HOME/.local/bin` ke `PATH`, serta hook generik yang memuat `/usr/share/atelier/shell.d/*.sh` lalu `~/.config/atelier/shell.d/*.sh`. Pembungkus Runit `systemctl`/`journalctl` tidak lagi berada di sini; di Artix Runit keduanya disediakan oleh paket `atelier-config-runit-shell`.
- `.xprofile` menjalankan `dbus-launch` bila `DBUS_SESSION_BUS_ADDRESS` belum ada dan menambahkan `$HOME/.local/bin` ke `PATH`.
- `.face` adalah gambar JPEG 662x663 (sebelumnya PNG 720x720 dari upstream); provenance/lisensi gambar perlu dicek sebelum produksi.
- Tidak ada penulisan ke `$HOME` saat pemasangan paket.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-shell/LICENSE`.
