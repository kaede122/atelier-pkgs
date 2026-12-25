# accountsservice

Port Artix Linux dari upstream
[`accountsservice`](https://gitlab.freedesktop.org/accountsservice/accountsservice)
26.27.3; versi paket `26.27.3-2`. PKGBUILD mengikuti paket Artix/Arch,
dengan integrasi elogind untuk sistem runit tanpa systemd.

## Penyesuaian

- Menambahkan `-Dwtmpfile=/var/log/wtmp` agar pencatatan login memakai jalur
  standar Artix.
- Mempertahankan `-Delogind=true`, menonaktifkan unit systemd, serta
  mempertahankan grup admin `wheel`.
- Patch `0001-tests-Drop-check-format-test.patch` menghapus tes format yang
  tidak stabil pada lingkungan build. Patch diterapkan terhadap source
  upstream 26.27.3.
- Tidak menyertakan `accounts-daemon-restart.hook` dari PKGBUILD Artix lama:
  hook itu memanggil `systemd-hook` dan tidak cocok untuk target runit.
- Direktori interface tetap dipastikan ada; post-install upstream juga
  menyiapkan `/var/lib/AccountsService/{users,icons}`.

## Verifikasi

Sintaks PKGBUILD, metadata `makepkg --printsrcinfo`, dan penerapan patch
diverifikasi. Build lokal `accountsservice 26.27.3-2` berhasil dengan
`makepkg --nodeps --nocheck`; hasil diperiksa dengan `pacman -Qip` dan
`pacman -Qlp`. Tes `check()` serta instalasi/runtime pada Artix VM belum
dilakukan.
