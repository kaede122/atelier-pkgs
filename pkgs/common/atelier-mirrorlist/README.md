# atelier-mirrorlist

Mirrorlist Pacman untuk kanal Atelier di SourceForge.

## Isi paket

- `/etc/pacman.d/atelier-common-mirrorlist`
- `/etc/pacman.d/atelier-artix-mirrorlist`
- `/usr/share/licenses/atelier-mirrorlist/LICENSE`

Kedua mirrorlist memakai `Server` dengan variabel `$arch` yang diperluas oleh
Pacman, sehingga selalu menunjuk subdirektori arsitektur yang benar. Kanal
`atelier-cachyos` belum dimasukkan sampai direktori dan paketnya benar-benar
diterbitkan.

## Konfigurasi pacman

SourceForge mengalihkan unduhan bertanda tangan ke URL mirror yang memiliki
query string. Downloader bawaan pacman 7.1.0 menambahkan `.sig` di belakang
query tersebut sehingga signature database gagal diunduh. Tambahkan
`XferCommand` berbasis curl berikut di bagian `[options]` (`curl` harus
terpasang), atau jalankan `strap.sh` yang menambahkannya otomatis bila belum
ada `XferCommand` lain:

```ini
[options]
XferCommand = /usr/bin/curl -fsSL --proto =https,http --connect-timeout 30 --max-time 3600 --retry 3 --retry-delay 2 -o %o %u
```

Konfigurasi repository:

```ini
[atelier-common]
SigLevel = Required
Include = /etc/pacman.d/atelier-common-mirrorlist

[atelier-artix]
SigLevel = Required
Include = /etc/pacman.d/atelier-artix-mirrorlist
```

Letakkan section Atelier di atas section repository sistem (biasanya
`[system]`). Pacman memakai repo pertama yang menyediakan paket, sehingga
paket Atelier didahulukan; paket yang tidak ada di Atelier tetap dicari ke
`[system]`, `[world]`, `[galaxy]`, `[extra]`, dan repo lain di bawahnya.
`strap.sh` menyisipkan `[atelier-common]`/`[atelier-artix]` sebelum section
repo pertama dan menghapus salinan lama agar tidak duplikat.

`strap.sh` memasang `XferCommand` hanya jika `[options]` belum memiliki
`XferCommand`, sehingga konfigurasi downloader kustom pengguna tidak ditimpa.
Paket ini hanya memasang mirrorlist. Bagian `[atelier-*]` di `pacman.conf`
ditambahkan oleh `strap.sh` atau secara manual. Kedua berkas mirrorlist
terdaftar di `backup=()` agar perubahan lokal tidak ditimpa diam-diam saat
upgrade.

## Lisensi

MIT.
