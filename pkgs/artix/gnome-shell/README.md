# gnome-shell

Port Artix Linux dari upstream
[`gnome-shell`](https://gitlab.gnome.org/GNOME/gnome-shell) 51.2; versi
paket `1:51.2-2`. Split `gnome-shell` dan `gnome-shell-docs` dipertahankan.

## Penyesuaian runit + elogind

- Build memakai `-Dsystemd=false`; paket utama menambah dependency
  `libelogind` dan `libmutter-51.so`.
- `revert-remove-gsm.patch` memulihkan notifikasi kesiapan shell kepada
  gnome-session. Worker non-systemd menggunakannya untuk menandai sesi siap.
- `ibus-preedit-compat.patch` menjaga kompatibilitas dengan API preedit IBus
  yang tersedia pada Artix.
- Patch Artix untuk libical 4 tidak disertakan: pada source 51.2 yang diuji,
  deklarasi terkait sudah memakai `const ICalProperty *`, sehingga patch
  tersebut terbalik/tidak dapat diterapkan.
- Tidak memakai patch `no-exe-introspection.patch` yang khusus untuk musl.

Source tambahan GVC, jasmine-gjs, dan libShew tetap dipatok ke commit paket
dasar. Sintaks, metadata, dan patch yang digunakan telah diverifikasi; build
penuh dan uji grafis pada VM belum dilakukan.
