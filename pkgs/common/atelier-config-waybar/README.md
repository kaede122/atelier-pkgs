# atelier-config-waybar

Template Waybar (bar, modul sistem, media, cuaca, tray) dari Nuroneko 1.1.1. Data varian custom dipakai karena `style.css`-nya yang lebih baru.

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-waybar`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/waybar/config.jsonc`
- `.config/waybar/style.css`

Template dipasang di:

```text
/usr/share/atelier/configs/waybar/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/waybar/ -type f
cp -a /usr/share/atelier/configs/waybar/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

## Komponen terkait

Aplikasi/komponen yang diharapkan: `waybar`, `bash`, `jq`, Nerd Font (mis. `ttf-jetbrains-mono-nerd`), `pacman-contrib` (`checkupdates`), `flatpak` (opsional), `yay`/`paru` (opsional), `playerctl`, `ncmpcpp` (opsional; aksi klik kanan media), `wireplumber` (`wpctl`), `brightnessctl`, `swaync`, `wlogout`, `blueman` (`blueman-manager`/`blueman-applet`), `nm-connection-editor` (`wifi-popup.sh`), `network-manager-applet`, dan skrip dari `atelier-config-scripts`. Dependensi wajib paket: `waybar`; komponen lain terdaftar sebagai `optdepends` di PKGBUILD. Di host pengujian, `ncmpcpp` sudah terpasang; `flatpak` belum.

## Catatan

- Tombol update memakai `sudo pacman -Syu`, lalu `flatpak update -y` hanya bila `flatpak` tersedia; sesuaikan bila tidak memakai `flatpak` atau memakai AUR helper.
- Skrip seperti `cavbar.sh`, `capslock.sh`, `media.sh`, `network.sh`, `sysinfo.sh`, `updates.sh`, dan `bluetooth.sh` dipanggil lewat `PATH`. Pastikan `~/.local/bin` ada di `PATH` sesi (wrapper `atelier-hyprland-session` dan konfigurasi Hyprland sudah menambahkannya) dan salin template `atelier-config-scripts` ke `~/.local/bin`.
- Tombol bluetooth memanggil `bluetooth-popup.sh` dan modul `custom/bluetooth` memakai `bluetooth.sh` (`return-type: json`, `interval: 2`) agar status ikon mengikuti kondisi adapter/koneksi; tombol network memanggil `wifi-popup.sh`, dan tombol power memanggil `wlogout -b 2`. Layout `/etc/wlogout/layout` dari paket `wlogout` sudah diuji menampilkan 6 tombol (Lock/Shutdown/Hibernate/Suspend/Logout/Reboot) tanpa perlu layout tambahan di `~/.config/wlogout`.
- Popup bluetooth/network memakai `hl.dsp.window.float({ action = "enable", ... })` (Hyprland 0.57 hanya memahami `toggle`/`enable`/`disable`; `set`/`unset` akan jatuh ke toggle) dan mengulang penerapan geometri sampai jendela `mapped` berukuran 600x500 di kanan atas (`monitor_w-610`, `40`). Sudah diuji: buka baru maupun saat jendela sudah ada; popup lama tetap floating saat popup lain dibuka.
- Scroll workspace diuji dengan `hl.dsp.focus({ workspace = "e-1" })` / `e+1`; klik kanan media diuji quoting-nya hingga membuka jendela `kitty` floating 800x600 di `1100,40` (`monitor_w-820`, `40`). Aksi DND memakai `swaync-client -d` dan status ikon mengikuti `swaync-client -D`.
- `custom/capslock` memakai `capslock.sh` (membaca `hyprctl devices -j` via `jq`, dengan fallback `grep`), bukan `xset` yang tidak berfungsi di Wayland.
- `custom/media` memakai `media.sh` (dari `atelier-config-scripts`) dengan `return-type: json`. Skrip memilih player MPRIS yang sedang `Playing` (prioritas `mpd` → `firefox` → `chromium` → `spotify`), lalu `Paused`; status `Stopped` diabaikan. JSON dibuat dengan `jq` sehingga judul bertanda kutip tetap valid. Aksi klik dan scroll memanggil `media.sh play-pause|next|previous`, bukan `playerctl` langsung, agar mengenai player yang sama. Bila `atelier-config-mpd` dipasang dan MPD sedang memutar lagu, MPD yang ditampilkan; jika tidak, Firefox/YouTube tetap tampil.
- `height` diset 40 (sebelumnya 38) karena modul membutuhkan tinggi minimum 40; peringatan Waybar hilang dan tinggi bar menjadi 40.
- Palet aksen disamakan dengan preview Nuroneko 1.1.1: `@primary` `#c89bf3`, `@primary-soft` `rgba(200, 155, 243, 0.18)`, `@primary-strong` `rgba(200, 155, 243, 0.28)`, `@on-primary` `#271d46` (sebelumnya aksen biru `#a8d8ff`). Warna lain mengikuti `style.css` varian Nuroneko 1.1.1 di staging; upstream `main` v2.0.0 tidak dipakai.
- Scroll workspace, klik kanan media, dan tombol bluetooth memakai dispatcher Lua Hyprland 0.57+ (`hyprctl dispatch 'hl.dsp...'`); tidak ada lagi `hyprctl dispatch` legacy di `config.jsonc`.
- Format jam tetap `{:%H:%M}` (24 jam) sesuai data staging; preview menampilkan `22:10 PM` yang tampaknya berasal dari iterasi berbeda. Ubah ke `{:%H:%M %p}` bila ingin meniru teks preview.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-waybar/LICENSE`.
