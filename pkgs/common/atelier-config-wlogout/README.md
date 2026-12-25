# atelier-config-wlogout

Template stylesheet Wlogout dari Nuroneko 1.1.1. Tata letak tombol memakai konfigurasi bawaan Wlogout (paket ini hanya menyediakan `style.css`).

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-wlogout`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/wlogout/style.css`

Template dipasang di:

```text
/usr/share/atelier/configs/wlogout/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/wlogout/ -type f
cp -a /usr/share/atelier/configs/wlogout/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

## Komponen terkait

Komponen terkait: `wlogout`, `hyprland`, dan skrip pendukung Hyprland.

## Catatan

- Tidak ada konfigurasi layout tombol yang disertakan upstream; `wlogout -b 2` memakai fallback `/etc/wlogout/layout` dari paket `wlogout`. Layout bawaan tersebut sudah diverifikasi di host menampilkan 6 tombol (Lock/Shutdown/Hibernate/Suspend/Logout/Reboot) dalam 2 kolom; `~/.config/wlogout/layout` kustom tetap opsional.
- Dependensi paket: `wlogout`.
- Tidak ada penulisan ke `$HOME` saat pemasangan paket.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-wlogout/LICENSE`.
