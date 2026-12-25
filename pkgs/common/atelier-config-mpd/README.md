# atelier-config-mpd

Integrasi MPD dan ncmpcpp untuk sesi Hyprland Atelier/Nuroneko 1.1.1.

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-mpd`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/mpd/mpd.conf` (template, memakai placeholder `@HOME@`)
- `.config/ncmpcpp/config` (template, memakai placeholder `@HOME@`)
- `atelier-mpd-session` (dipasang ke `/usr/bin`)

Template dipasang di:

```text
/usr/share/atelier/configs/mpd/
```

## Cara kerja

`atelier-mpd-session` dipanggil dari autostart Hyprland. Skrip ini:

1. Menyalin template ke `~/.config/mpd/mpd.conf` dan `~/.config/ncmpcpp/config` bila belum ada, sambil mengganti `@HOME@` dengan direktori home pengguna.
2. Membuat `~/.local/share/mpd/playlists`.
3. Menjalankan `mpd` bila belum berjalan, lalu menunggu `mpc status` berhasil.
4. Menjalankan `mpd-mpris -no-instance` agar MPD terdaftar sebagai `org.mpris.MediaPlayer2.mpd`.

Dengan begitu Waybar dan `media.sh` dapat menampilkan MPD melalui `playerctl`, dan `ncmpcpp` dapat langsung terhubung ke `127.0.0.1:6600`.

## Pemasangan manual

Paket ini tidak menulis `$HOME` atau `/etc` saat dipasang. Template hanya disalin oleh `atelier-mpd-session` saat sesi berjalan. Untuk menyalin manual:

```bash
find /usr/share/atelier/configs/mpd/ -type f
mkdir -p ~/.config/mpd ~/.config/ncmpcpp ~/.local/share/mpd/playlists
sed "s|@HOME@|$HOME|g" /usr/share/atelier/configs/mpd/.config/mpd/mpd.conf > ~/.config/mpd/mpd.conf
sed "s|@HOME@|$HOME|g" /usr/share/atelier/configs/mpd/.config/ncmpcpp/config > ~/.config/ncmpcpp/config
```

## Komponen terkait

- `mpd`, `mpc`, `mpd-mpris` (wajib)
- `ncmpcpp` (opsional; klik kanan modul media Waybar)
- `atelier-config-hyprland` (memanggil `atelier-mpd-session` dari `exec-once`)
- `atelier-config-scripts` (`media.sh` memprioritaskan MPD saat playing)

## Catatan

- `music_directory` mengarah ke `~/Music`. Isi direktori tersebut dengan file musik, lalu jalankan `mpc update`.
- Output audio memakai `pipewire`. Bila sistem tidak memakai PipeWire, ganti `type` menjadi `pulse` di `~/.config/mpd/mpd.conf`.
- Service `mpd-runit` tidak dipakai; MPD berjalan sebagai proses user agar dapat membaca `~/Music` tanpa pengaturan izin tambahan.
- Tidak ada penulisan ke `$HOME` saat pemasangan paket; penyalinan template dilakukan saat sesi berjalan.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-mpd/LICENSE`.
