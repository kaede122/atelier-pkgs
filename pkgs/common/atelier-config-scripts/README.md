# atelier-config-scripts

Template skrip pengguna Nuroneko 1.1.1 untuk Waybar, wallpaper, screenshot, OCR, clipboard, dan profil daya, diambil dari varian `-custom` (yang memiliki `wallpaper-init`).

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-scripts`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.local/bin/`: 30 skrip (`battery.sh`, `bluetooth.sh`, `bluetooth-popup.sh`, `brightness.sh`, `capslock.sh`, `cavbar.sh`, `cliphist.sh`, `dnd.sh`, `emoji`, `keybinds`, `media.sh`, `mic.sh`, `network.sh`, `network-traffic.sh`, `ocr-copy`, `power-profile`, `power/power-profile-{balance,performance,powersave,status}`, `screenshot`, `sysinfo.sh`, `toggle-floating`, `updates.sh`, `volume.sh`, `wallpaper-init`, `wallpaper-random`, `wallpaper-select`, `wallpaper-set`, `wifi-popup.sh`)
- `.local/bin/safe-suspend` (ditambahkan; dirujuk `hypridle.conf` tetapi tidak ada di arsip upstream; total 31 skrip terpasang)
- `bluetooth-popup.sh` dan `capslock.sh` ditambahkan karena belum ada di arsip staging; `screenshot` ditulis ulang agar aman terhadap pembatalan `slurp`/ketiadaan `notify-send`/`wl-copy`.

Template dipasang di:

```text
/usr/share/atelier/configs/scripts/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/scripts/ -type f
cp -a /usr/share/atelier/configs/scripts/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

## Komponen terkait

Dependensi wajib paket: `bash`, `hyprland` (`hyprctl`), dan `jq`. Komponen opsional terdaftar sebagai `optdepends` di PKGBUILD: `awww`, `grim`, `slurp`, `wl-clipboard`, `cliphist`, `rofi`, `rofimoji`, `imagemagick`, `tesseract` (OCR), `playerctl`, `wireplumber` (`wpctl`), `brightnessctl`, `power-profiles-daemon` (`powerprofilesctl`) atau `cpupower`, `pacman-contrib` (`checkupdates`), `yay`/`paru` (opsional), `libnotify` (`notify-send`), `swaync` (`swaync-client`), `nm-connection-editor`, `network-manager-applet` (tray), `blueman` (`blueman-manager`), `bluez-utils` (`bluetoothctl`), `iw`, `iproute2`, dan `wlogout` (keybind power menu). Status host pengujian: `rofimoji` belum terpasang; `ncmpcpp`, `mpd`, `mpc`, dan `mpd-mpris` sudah terpasang untuk pengujian media.

## Catatan

- `toggle-floating` diuji: jendela aktif 1896x1016 menjadi floating 1056x594 (55% dari monitor 1920x1080) lalu kembali tiled saat dipanggil ulang.
- `wifi-popup.sh` dan `bluetooth-popup.sh` memakai `hl.dsp.exec_cmd` dengan rule `float`/`size`/`move` (`monitor_w-610`, `40`), lalu menunggu client `mapped` dan mengulang `hl.dsp.window.float`, `hl.dsp.window.resize`, `hl.dsp.window.move`, `hl.dsp.focus` sampai geometri `true 600 500 1310 40` tercapai. Dispatcher `hl.dsp.window.float` di Hyprland 0.57.2 hanya mengenali `toggle`/`enable`/`disable`; memakai `action = "set"` justru jatuh ke toggle, sehingga skrip memakai `action = "enable"`. Kedua popup diuji untuk jendela baru maupun pemanggilan ulang (fokus ulang tanpa merusak status floating popup lain).
- `capslock.sh` membaca status `capsLock` dari `hyprctl devices -j` lewat `jq` (fallback `grep`), bukan `xset` yang tidak bekerja di Wayland; skrip tidak mengeluarkan apa pun saat Caps Lock mati.
- `updates.sh` memakai `checkupdates` dengan batas waktu 15 detik dan fallback `pacman -Qu` bila `checkupdates` tidak tersedia; `yay`/`paru` tetap opsional. Diuji di host: `{"text":"󰊠 0","class":"normal"}` dalam batas waktu.
- `media.sh` memilih player MPRIS yang sedang `Playing` (prioritas `mpd` → `firefox` → `chromium` → `spotify`), lalu yang `Paused`; player `Stopped` diabaikan. Output JSON dibuat dengan `jq -cn --arg`, sehingga judul yang mengandung tanda kutip atau backslash tetap valid. Subcommand `media.sh play-pause|next|previous` dipakai Waybar agar aksi klik/scroll mengenai player yang sama. Selama teks panjang di-scroll, player/status/judul diperiksa ulang tiap 8 tick (~2,4 detik) agar pergantian player atau lagu tidak tertahan sampai siklus scroll selesai. Bila MPD/`mpd-mpris` belum berjalan, modul tetap menampilkan Firefox; integrasi MPD disediakan paket `atelier-config-mpd`.
- `screenshot` memeriksa ketersediaan `wl-copy`/`notify-send`, menangani pembatalan `slurp`, dan mendukung mode `full`, `region`, serta `active`; pengujian `/tmp` berhasil menghasilkan PNG di `~/Pictures/Screenshots/`.
- `wallpaper-init` menjalankan `awww-daemon --format argb` dan menunggu sampai `awww query` berhasil. Koleksi dibaca rekursif dari `~/Pictures/atelier-wallpaper-packs` (mengikuti `XDG_PICTURES_DIR` bila diatur); bila kosong, skrip memakai fallback baca-saja `/usr/share/atelier/configs/wallpaper-packs/Pictures/atelier-wallpaper-packs`.
- `wallpaper-random` dan `wallpaper-select` memakai direktori koleksi dan fallback yang sama, sehingga gambar di subdirektori kategori (`Anime/`, `Branding/`, `Nature/`) ikut terdaftar.
- `wallpaper-init`/`wallpaper-set` menyimpan symlink wallpaper aktif di `~/Pictures/atelier-wallpaper-packs/.current`; `hyprlock` dan `hyprpaper` di `atelier-config-hyprland` merujuk path tersebut.
- `wallpaper-set` (varian `-custom`) membuat direktori pengguna yang diperlukan, memulai `awww-daemon` bila perlu, dan menulis ke `~/Pictures/atelier-wallpaper-packs`, `~/.local/state`, `~/.cache`, serta log daemon; tidak menulis ke `/usr/share` atau background SDDM.
- `safe-suspend` mengunci sesi lalu suspend via `loginctl` (systemd-logind/elogind), dengan fallback `systemctl`; tidak bergantung pada init tertentu.
- `power-profile-*` memakai `sudo` untuk `cpupower`/sysfs.
- Semua skrip dipasang dengan mode `0755` dan tidak dijalankan otomatis saat pemasangan paket.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-scripts/LICENSE`.
