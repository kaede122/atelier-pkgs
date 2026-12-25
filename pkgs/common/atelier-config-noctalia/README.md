# atelier-config-noctalia

Template konfigurasi Noctalia shell yang netral terhadap compositor/WM. Paket ini
merupakan hasil pemecahan `atelier-noctalia-niri-config`: konfigurasi Noctalia kini
berdiri sendiri dan tidak lagi membawa config Niri, `apply` template Niri, maupun state
yang terikat ke compositor tertentu.

## Isi paket

- `.local/state/noctalia/settings.toml` — konfigurasi Noctalia (file ini menang atas
  `~/.config/noctalia/config.toml` karena merupakan lapisan override GUI/state).
- `.local/state/noctalia/state.toml` — state internal Noctalia tanpa penanda template
  compositor.

Template dipasang di:

```text
/usr/share/atelier/configs/noctalia/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang.
Salin template secara manual setelah meninjau isinya dan membackup file yang sudah ada:

```bash
find /usr/share/atelier/configs/noctalia/ -type f
cp -a /usr/share/atelier/configs/noctalia/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia. Karena `settings.toml` dan `state.toml`
> berada di `~/.local/state/noctalia/`, file tersebut akan ditulis ulang oleh Noctalia
> saat pengaturan diubah melalui GUI.

## Catatan universal lintas WM

- `theme.templates.builtin_ids` dikosongkan sehingga Noctalia tidak mengaktifkan template
  compositor tertentu (sebelumnya `niri`).
- `umbriel_overview_type_to_launch_enabled` dihapus karena khusus compositor Umbriel.
- Widget lockscreen yang terikat ke output `HDMI-A-3` dan `eDP-1` dihapus; lockscreen
  dibiarkan nonaktif dengan konfigurasi minimal.
- `state.toml` tidak lagi memuat `[theme_templates] applied_builtin_ids = "niri"`.
- Autostart bukan tanggung jawab Noctalia maupun paket ini. Jalankan `noctalia` lewat
  mekanisme autostart compositor yang dipakai, misalnya profil `profiles/noctalia.kdl`
  pada `atelier-config-niri` atau `exec-once = noctalia` di Hyprland. Jika Waybar juga
  dijalankan, nonaktifkan salah satu bar agar tidak tampil ganda.
- Template compositor Noctalia dapat diaktifkan terpisah oleh pengguna melalui config
  `~/.config/noctalia/` bila diinginkan; konfigurasi universal ini sengaja tidak
  mengikatkan diri ke salah satunya.

## Komponen terkait

Dependensi wajib: `noctalia`.

## Lisensi

Metadata memakai `license=('custom')` karena sumber lama tidak menyertakan berkas
`LICENSE`. Audit provenance/lisensi sebelum paket dipublikasikan di kanal produksi.
