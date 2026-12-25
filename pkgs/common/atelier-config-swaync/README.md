# atelier-config-swaync

Template notification center/control center SwayNC dari Nuroneko 1.1.1.

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-swaync`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/swaync/config.json`
- `.config/swaync/style.css`

Template dipasang di:

```text
/usr/share/atelier/configs/swaync/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/swaync/ -type f
cp -a /usr/share/atelier/configs/swaync/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

## Komponen terkait

Komponen terkait: `swaync`, `swaync-client`, `bluetoothctl` (`bluez-utils`), `networkmanager`/`nmcli`, `dnd.sh` dan `updates.sh` dari `atelier-config-scripts`.

## Catatan

- Tombol Bluetooth di widget memanggil `bluetoothctl`; layanan Bluetooth/NetworkManager harus diaktifkan sesuai init system oleh pengguna, bukan oleh paket template ini.
- Tidak ada penulisan ke `$HOME` atau `/etc` saat paket dipasang.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-swaync/LICENSE`.
