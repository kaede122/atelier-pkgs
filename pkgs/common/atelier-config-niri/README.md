# atelier-config-niri

Template konfigurasi compositor Niri yang berdiri sendiri. Paket ini merupakan hasil
pemecahan `atelier-noctalia-niri-config`: konfigurasi Niri tidak lagi menyertakan atau
menggantungkan diri pada file `noctalia.kdl` bawaan lama. Integrasi shell (Waybar atau
Noctalia) dipisahkan ke profil yang di-include secara eksplisit.

## Isi paket

- `.config/niri/config.kdl` — konfigurasi dasar Niri tanpa autostart shell dan tanpa
  `layer-rule` Noctalia.
- `.config/niri/profiles/waybar.kdl` — profil Waybar (`spawn-at-startup "waybar"`),
  tanpa integrasi Noctalia.
- `.config/niri/profiles/noctalia.kdl` — profil Noctalia (`spawn-at-startup "noctalia"`,
  blur layer Noctalia, dan `place-within-backdrop`).

Template dipasang di:

```text
/usr/share/atelier/configs/niri/.config/niri/
├── config.kdl
└── profiles/
    ├── waybar.kdl
    └── noctalia.kdl
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang.
Salin template secara manual setelah meninjau isinya dan membackup file yang sudah ada:

```bash
find /usr/share/atelier/configs/niri/ -type f
cp -a /usr/share/atelier/configs/niri/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia. Pastikan backup konfigurasi Niri yang
> sudah ada sebelum menyalin.

## Memilih profil shell

`config.kdl` memuat salah satu profil berikut:

```kdl
include "profiles/waybar.kdl"
// include "profiles/noctalia.kdl"
```

- **Waybar (default):** biarkan baris `include "profiles/waybar.kdl"` aktif dan komentari
  baris Noctalia. Config Niri yang termuat tidak berisi autostart Noctalia maupun
  `layer-rule` untuk namespace `^noctalia-`.
- **Noctalia:** komentari baris Waybar dan aktifkan baris `include "profiles/noctalia.kdl"`.
  Profil ini menambahkan autostart Noctalia, blur untuk
  `^noctalia-(panel|dock|notification|osd)$`, dan `place-within-backdrop` untuk
  `^noctalia-backdrop`.

Jangan mengaktifkan kedua profil bersamaan agar bar tidak tampil ganda. Paket
`atelier-config-noctalia` tetap universal dan tidak terikat ke profil Niri.

## Catatan

- Warna statis dari konfigurasi lama (focus-ring, border, tab-indicator, insert-hint,
  dan recent-windows highlight) di-inline langsung ke `niri-config.kdl` agar tampilan
  tetap sama tanpa include lama.
- Autostart polkit tetap berada di `config.kdl` karena tidak terkait pilihan shell.
- Launcher aplikasi pada `Mod+D` memakai `rofi -show drun`; tema dan konfigurasi Rofi
  disediakan paket terpisah `atelier-config-rofi`.
- Dependensi wajib: `niri`. Waybar/Noctalia dipasang terpisah sesuai profil yang dipilih.
- Metadata memakai `license=('custom')` karena sumber lama tidak menyertakan berkas
  `LICENSE`. Audit provenance/lisensi sebelum paket dipublikasikan di kanal produksi.
