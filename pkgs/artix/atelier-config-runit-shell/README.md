# atelier-config-runit-shell

Paket khusus **Artix Linux + Runit** yang menyediakan pembungkus layanan
`systemctl` dan `journalctl` untuk Bash, Zsh, dan Fish.

Paket ini dipisahkan dari `atelier-config-shell`, `atelier-config-zsh`, dan
`atelier-config-fish` agar template common tetap universal dan tidak membawa
logika Runit ke CachyOS atau Artix non-Runit.

## Isi paket

- `runit.sh` → `/usr/share/atelier/shell.d/90-runit.sh`
  - Mendefinisikan fungsi `systemctl` dan `journalctl` untuk Bash dan Zsh.
- `runit.fish` → `/usr/share/atelier/fish.d/90-runit.fish`
  - Mendefinisikan fungsi `systemctl` dan `journalctl` untuk Fish.
- `LICENSE` → `/usr/share/licenses/atelier-config-runit-shell/LICENSE`

Paket tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat
pemasangan.

## Pemuatan universal

Template common sudah menyediakan hook generik:

- `atelier-config-shell/.bashrc` dan `atelier-config-zsh/.zshrc` memuat
  `/usr/share/atelier/shell.d/*.sh`, lalu
  `~/.config/atelier/shell.d/*.sh` (atau `$XDG_CONFIG_HOME/atelier/shell.d`).
- `atelier-config-fish/config.fish` memuat `/usr/share/atelier/fish.d/*.fish`,
  lalu `~/.config/atelier/fish.d/*.fish` (atau
  `$XDG_CONFIG_HOME/atelier/fish.d`).

Karena itu paket ini tidak perlu mengedit `.bashrc`, `.zshrc`, atau
`config.fish`. Cukup pasang paket dan buka shell baru.

## Guard Runit

Kedua snippet hanya mendefinisikan fungsi bila sistem benar-benar memakai
Runit:

- `/etc/runit` harus ada.
- Perintah `sv` harus tersedia.

Jika guard gagal, snippet tidak mendefinisikan apa pun sehingga perintah
`systemctl`/`journalctl` asli tidak tertimpa. Paket juga menyatakan
`depends=('runit')` sehingga hanya dapat dipasang pada target Artix Runit.

## Perilaku pembungkus

Fungsi `systemctl` menerima aksi berikut:

```text
start stop restart reload status enable disable list list-units list-unit-files avail
```

Fungsi `journalctl` tanpa argumen menampilkan 50 baris terakhir `dmesg`;
dengan nama layanan, ia mengikuti `/var/log/<layanan>/current` atau
`/var/log/<layanan>.log` bila tersedia.

Semua aksi yang memerlukan hak istimewa memakai `sudo`.

## Override pengguna

Snippet di direktori pengguna dimuat setelah direktori sistem, sehingga
pengguna dapat menimpa atau menambahkan fungsi lewat berkas `.sh`/`.fish`
sendiri tanpa mengubah paket.

## Pengujian

Validasi source-tree mencakup sintaks Bash/Zsh, `makepkg --printsrcinfo`,
pembangunan paket, dan inspeksi daftar berkas. Uji runtime penuh memerlukan
Artix Linux dengan Runit terpasang (tidak tersedia di host pengembangan saat
paket dibuat).

## Lisensi

Kode pembungkus berasal dari template Nuroneko oleh Aiko (MIT License).
Berkas `LICENSE` disertakan di `/usr/share/licenses/atelier-config-runit-shell/LICENSE`.
