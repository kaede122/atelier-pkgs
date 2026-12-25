# atelier-config-hyprland

Template konfigurasi Hyprland dan komponen terkait dari Nuroneko 1.1.1 (varian `-custom`, yang menyertakan `wallpaper-init` dan `hyprland.lua`).

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-hyprland`** dan menjadi bagian kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.config/hypr/`: `hyprland.conf`, `hypridle.conf`, `hyprlock.conf`, `hyprpaper.conf`, `keybinds_ui.txt`, `hyprland.lua`, dan `configs/*.conf`
- `.config/hyprshade/config.toml`
- `.config/kanshi/config.example` (hanya contoh)
- `/usr/bin/atelier-hyprland-session`: wrapper sesi yang menyediakan D-Bus sesi di `$XDG_RUNTIME_DIR/bus`, dengan `<standard_session_servicedirs/>` agar aktivasi service D-Bus (termasuk `xdg-desktop-portal`) berfungsi
- `/usr/share/wayland-sessions/atelier-hyprland.desktop`: entri sesi "Hyprland (Atelier)" untuk SDDM/display manager (tidak menimpa `hyprland.desktop` milik paket `hyprland`)

Template konfigurasi dipasang di:

```text
/usr/share/atelier/configs/hyprland/
```

## Pemasangan manual

Paket ini tidak menulis `$HOME` atau `/etc` saat dipasang. Selain template di atas, paket hanya memasang wrapper sesi dan desktop entry ke `/usr/bin` serta `/usr/share/wayland-sessions` untuk integrasi login. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/hyprland/ -type f
cp -a /usr/share/atelier/configs/hyprland/. "$HOME/"
```

> Helper `atelier-config-apply` belum tersedia; pastikan backup file pengguna yang sudah ada sebelum menyalin.

Untuk sesi SDDM, pilih **Hyprland (Atelier)** di pemilih sesi. Wrapper akan memakai ulang bus yang sudah berjalan di `$XDG_RUNTIME_DIR/bus` atau menjalankan `dbus-run-session` dengan bus di path tersebut, lalu menjalankan `/usr/bin/start-hyprland` (fallback `Hyprland`).

Wrapper telah diuji dengan perintah pengganti `start-hyprland` di direktori runtime terisolasi: tanpa bus membuat socket kanonik `$XDG_RUNTIME_DIR/bus` dan membersihkannya saat sesi selesai; bus yang masih hidup dipakai ulang; socket mati atau file biasa di path bus dihapus lalu bus baru dibuat. Pengujian login SDDM nyata belum dilakukan dari sesi host ini (memerlukan pemasangan paket dan logout).

## Komponen terkait

Dependensi wajib paket: `hyprland` dan `dbus` (wrapper memakai `dbus-run-session`/`dbus-send`). Komponen opsional juga dicantumkan sebagai `optdepends` di PKGBUILD dan README: `atelier-config-scripts`, `atelier-config-mpd`, `awww`, `hyprlock`, `hypridle`, `hyprpaper`, `hyprshade` (AUR), `kanshi`, `polkit-gnome`, `xdg-desktop-portal-hyprland`, `blueman` (`blueman-applet`/`blueman-manager`), `network-manager-applet`, `swaync`, dan `waybar`. Status host pengujian: `hyprland` 0.57.2, `dbus`, `hyprlock`, `hypridle`, `polkit-gnome`, `xdg-desktop-portal-hyprland`, `blueman`, `network-manager-applet`, `swaync`, dan `waybar` tersedia; `hyprpaper` dan `hyprshade` belum terpasang; `mpd`, `mpc`, `mpd-mpris`, dan `ncmpcpp` sudah terpasang untuk pengujian media.

## Catatan

- `autostart.conf` dinormalisasi: agen polkit dicari di `/usr/lib/polkit-gnome/...` maupun `/usr/libexec/polkit-gnome/...` alih-alih path Arch saja.
- `hyprlock.conf` dan `hyprpaper.conf` memakai wallpaper aktif dari `~/Pictures/atelier-wallpaper-packs/.current`, symlink yang dikelola `wallpaper-set` dari `atelier-config-scripts`.
- `hypridle.conf` merujuk `~/.local/bin/safe-suspend`; skrip tersebut disediakan paket `atelier-config-scripts` dan ditambahkan karena tidak ada di arsip upstream.
- Konfigurasi autostart memakai `dbus-update-activation-environment` tanpa flag `--systemd`, sehingga tidak bergantung pada systemd.
- `hyprland.lua` adalah konfigurasi aktif pada Hyprland 0.55+ yang mendukung konfigurasi Lua; `hyprland.conf` dan `configs/*.conf` dipertahankan sebagai referensi legacy.
- `hyprland.lua` memakai dispatcher Lua (`hl.dsp.focus`, `hl.dsp.window.*`, `hl.dsp.exec_cmd`), bukan `hyprctl dispatch` legacy. `PATH` pengguna ditambahkan dengan deduplikasi agar reload berulang tidak menumpuk entri `~/.local/bin`; `SUPER + Tab` memfokuskan workspace sebelumnya lewat `hl.dsp.focus({ workspace = "previous" })`.
- `variables.conf` juga memakai `hyprctl dispatch 'hl.dsp.exit()'` untuk `$logout` (konfigurasi legacy tetap sinkron dengan API Lua).
- Autostart menyertakan `blueman-applet` di samping `nm-applet` dan `waybar`.
- Autostart memanggil `atelier-mpd-session` (paket `atelier-config-mpd`) setelah `dbus-update-activation-environment`. Skrip tersebut menyalin template MPD/ncmpcpp bila belum ada, menjalankan `mpd`, lalu `mpd-mpris -no-instance`; bila `mpd` tidak terpasang, skrip keluar tanpa error.
- `hyprland.lua` aktif dimuat oleh Hyprland 0.57.2 di host; reload konfigurasi berhasil tanpa error dan bind `SUPER + Tab`, `PATH` dengan deduplikasi, serta autostart `blueman-applet` terverifikasi.
- Kebijakan opacity: semua window solid secara default (opacity `1.0`); hanya terminal emulator yang diizinkan transparan (`0.96`) melalui allowlist kelas di `hyprland.lua` dan `rules.conf` (Kitty, Ghostty, Konsole, Alacritty, foot, WezTerm, GNOME Console/Terminal, Xfce Terminal, Tilix, Terminator, QTerminal, LXTerminal, xterm, urxvt, st, Sakura, BlackBox, Yakuake). Aplikasi lain seperti Dolphin (`org.kde.dolphin`) dan OBS Studio tetap solid. Aturan `layer_rule` hanya mengatur blur layer UI dan tidak memberikan opacity ke window aplikasi.
- Wrapper sesi memuat `<standard_session_servicedirs/>` pada konfigurasi bus D-Bus privat. Sebelumnya direktif ini tidak ada sehingga bus tidak dapat mengaktifkan service D-Bus apa pun; akibatnya `xdg-desktop-portal` tidak pernah dijalankan dan OBS Studio di Wayland tidak menampilkan sumber `Screen Capture (PipeWire)` (log OBS: `Failed to register with host portal ... org.freedesktop.portal.Desktop was not provided by any .service files` dan `[pipewire] No capture sources available`). Setelah perbaikan dan restart sesi, `org.freedesktop.portal.ScreenCast` tersedia (source type monitor/window/virtual) dan tangkapan layar OBS berfungsi.
- Template ini tidak mengubah `$HOME`; konfigurasi ditimpa hanya jika pengguna menyalinnya.

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-hyprland/LICENSE`.
