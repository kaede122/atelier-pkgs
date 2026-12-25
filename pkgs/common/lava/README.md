# lava

Paket LAVA `2026.10` (Linaro Automated Validation Architecture) untuk Atelier
Workstation (`atelier-common`, `any`). Dibangun sebagai satu package base
split yang menghasilkan enam paket: lima komponen dan satu metapackage.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | LAVA — https://lavasoftware.org (source: https://gitlab.com/lava/lava) |
| Rilis | `2026.10` |
| Berkas sumber | `lava-2026.10.tar.gz` (top-level `lava-2026.10/`) |
| SHA-256 | `3cff174a10bcaf227a486c83a04a2406e3c651fc81d4725cd52c2a0d80201b5e` |
| Lisensi | `GPL-2.0-or-later` (metadata `pyproject.toml`; mayoritas berkas ber-SPDX `GPL-2.0-or-later`, 8 berkas `GPL-3.0-or-later` termasuk `setup.py`; `COPYING` berisi teks GPLv2) |
| Arsitektur | `any` |
| Patch upstream | Tidak ada; source upstream dipasang tanpa patch. Penyesuaian dilakukan saat build/package (lihat di bawah) |

## Paket yang dihasilkan

`pkgbase=lava`, `pkgname=(lava-common lava-coordinator lava-dispatcher
lava-dispatcher-host lava-server lava)`. Setiap komponen dipilih lewat argumen
`lava-<komponen>` pada `setup.py` upstream.

| Paket | Isi utama | Dependensi runtime (`depends`) |
|---|---|---|
| `lava-common` | Pustaka Python bersama `lava_common`, `/usr/share/lava-common/lava-schema.py`, metadata `.egg-info` bersama | `python`, `python-jinja`, `python-requests`, `python-sentry_sdk`, `python-voluptuous`, `python-yaml` |
| `lava-coordinator` | Biner `/usr/bin/lava-coordinator`, config `/etc/lava-coordinator/*`, unit `lava-coordinator.service`, logrotate | `lava-common`, `python` |
| `lava-dispatcher` | `/usr/bin/lava-worker`, `lava-run`, `lava-outerr`; config `/etc/lava-dispatcher/*`, `/etc/exports.d/lava-dispatcher-nfs.exports`, `/etc/modprobe.d/lava-modules.conf`; kunci VM dinamis; unit `lava-worker.service`; logrotate | `bmap-tools`, `e2fsprogs`, `fakeroot`, `iproute2`, `lava-common`, `python`, `python-aiohttp`, `python-configobj`, `python-jinja`, `python-magic`, `python-pexpect`, `python-pyudev`, `python-requests`, `python-sentry_sdk`, `python-setproctitle`, `python-urllib3`, `python-yaml`, `tar` |
| `lava-dispatcher-host` | `/usr/bin/lava-dispatcher-host`, `lava-dispatcher-host-server`, `lava-docker-worker`; config `/etc/lava-dispatcher-host/*`, `/etc/modules-load.d/lava-dispatcher-host-modules.conf`; unit/socket systemd; logrotate | `lava-common`, `python`, `python-jinja`, `python-pyudev`, `python-requests`, `python-sentry_sdk`, `python-urllib3` |
| `lava-server` | Aplikasi Django `lava_server`, `lava_scheduler_app`, `lava_results_app`, `lava_rest_app`; `/usr/bin/lava-server` (upstream `manage.py`); device-types, template/static, config `/etc/lava-server/*`, `/usr/share/lava-server/postinst.py`; unit gunicorn/celery/publisher/scheduler; logrotate | `gunicorn`, `lava-common`, `python`, `python-aiohttp`, `python-asgiref`, `python-celery`, `python-defusedxml`, `python-django`, `python-django-allauth`, `python-django-environ`, `python-django-filter`, `python-django-rest-framework`, `python-django-tables2`, `python-djangorestframework-filters`, `python-drf-extensions`, `python-jinja`, `python-junit-xml`, `python-more-itertools`, `python-psycopg2`, `python-pyzmq`, `python-requests`, `python-tap-py`, `python-whitenoise`, `python-yaml` |
| `lava` | Metapackage kosong (hanya lisensi); menarik seluruh komponen | `lava-common`, `lava-coordinator`, `lava-dispatcher`, `lava-dispatcher-host`, `lava-server` |

Tiga dependensi `lava-server` (`python-djangorestframework-filters`,
`python-drf-extensions`, `python-tap-py`) adalah paket baru di `common/`
karena tidak tersedia di repo resmi/AUR. Ketiganya harus sudah tersedia di
mirror sebelum `lava` dipasang (lihat catatan build order di
`docs/PACKAGE_MAPPING.md`).

## Opsional dan integrasi yang tidak tersedia

`optdepends` per paket (semuanya sudah diverifikasi ada di repo target /
BlackArch):

- `lava-dispatcher`: `android-tools`, `bridge-utils` (BlackArch),
  `debootstrap`, `dfu-util`, `docker`, `git`, `inetutils`, `nfs-utils`,
  `openocd`, `python-libguestfs`, `qemu-img`, `qemu-system-arm`,
  `qemu-system-mips`, `qemu-system-x86`, `rclone`, `rpcbind`, `rsync`,
  `ser2net`, `sudo`, `tftp-hpa`, `uboot-tools`, `unzip`, `wget`, `xz`, `zstd`.
- `lava-dispatcher-host`: `bpf`, `docker`, `python-bcc`.
- `lava-server`: `apache`, `openssh`, `postgresql`, `python-django-auth-ldap`
  (paket baru di `common/`, untuk backend autentikasi LDAP),
  `python-django-debug-toolbar`, `python-elasticsearch`, `python-gevent`,
  `python-ldap`, `python-pymongo`, `python-redis`.

Modul/opsi yang **sengaja tidak dijadikan hard depends** karena opsional dan
tidak tersedia di repo target/AUR (audit grep/AST 2026-12-18):

| Modul/opsi | Titik pakai di source | Perilaku bila diaktifkan |
|---|---|---|
| `mozilla_django_oidc` | `lava_server/settings/common.py`, `urls.py`, `oidc_sso.py` | Hanya diperlukan bila `AUTH_OIDC` dikonfigurasi |
| `matomo` | `lava_server/templatetags/server.py`, settings | Hanya untuk integrasi analitik Matomo |
| `avh_api` | `tests/lava_dispatcher/test_avh.py` (dan action AVH) | Hanya untuk action/tes AVH; import di dalam fungsi |
| `remote_pdb` | `lava_dispatcher/runner.py` | Hanya untuk mode debug remote |
| `pytest-random-order` | hanya dev/test dependency (`uv.lock`, test) | Tidak diperlukan runtime |
| `google.cloud.firestore` | `lava_scheduler_app/logutils.py` (`LogsFirestore`) | Hanya bila backend log Firestore dipakai |
| `contextlib2` | tidak ditemukan di source `lava-2026.10` | Tidak dibutuhkan |

Jangan menambahkan modul-modul di atas ke `depends` sebelum tersedia di
repo/mirror target; fitur terkait memang tidak aktif pada instalasi standar.

## Penyesuaian packaging

Semua perubahan berikut terdokumentasi di `PKGBUILD`:

1. **Split komponen**: setiap komponen dipasang terpisah dengan
   `SETUPTOOLS_SCM_PRETEND_VERSION="$pkgver" python setup.py install
   --root="$pkgdir" --prefix=/usr --no-compile lava-<komponen>`.
   `rm -rf build` dijalankan sebelum tiap komponen karena `setup.py` memakai
   direktori `build/` bersama.
2. **Versi setuptools-scm**: tarball rilis tidak membawa metadata git,
   sehingga `SETUPTOOLS_SCM_PRETEND_VERSION=2026.10` wajib diset. Fallback
   versi `lava_common/version.py` membaca `lava_common/VERSION`.
3. **Egg-info hanya di `lava-common`**: `setup.py install` setiap komponen
   menghasilkan `lava-2026.10-py3.14.egg-info` yang sama; file tersebut
   dihapus dari komponen selain `lava-common` agar tidak terjadi konflik
   berkas antar-paket. `lava_common/version.py` tidak bergantung pada
   metadata distribusi sehingga komponen lain tetap berfungsi.
4. **Kunci VM dinamis**: upstream `setup.py` memaksa mode `0600` untuk semua
   berkas `dynamic_vm_keys`; packaging Debian membuat `lava.pub` dapat dibaca
   publik. `PKGBUILD` mengembalikan `lava.pub` ke mode `0644` (kunci privat
   `lava` tetap `0600`).
5. **Unit gunicorn**: ExecStart unit `lava-server-gunicorn.service` diubah
   dari `/usr/bin/gunicorn3` menjadi `/usr/bin/gunicorn` karena paket
   `gunicorn` Arch/Artix hanya menyediakan `/usr/bin/gunicorn`.
6. **Logrotate gunicorn**: blok `postrotate ... invoke-rc.d lava-server-gunicorn
   ... endscript` (khusus Debian) dihapus dari
   `etc/logrotate.d/lava-server-gunicorn-log` karena `invoke-rc.d` tidak ada di
   Arch/Artix dan akan membuat rotasi log gagal.
7. **Lisensi**: `COPYING` dipasang ke `/usr/share/licenses/<pkg>/COPYING` di
   setiap paket.
8. **`backup[]`**: berkas konfigurasi berikut ditandai `backup` agar perubahan
   admin tidak hilang saat upgrade (pacman menyimpan `.pacnew`):
   - `lava-coordinator`: `/etc/lava-coordinator/lava-coordinator`,
     `/etc/lava-coordinator/lava-coordinator.conf`
   - `lava-dispatcher`: `/etc/exports.d/lava-dispatcher-nfs.exports`,
     `/etc/lava-dispatcher/lava-worker`, `/etc/modprobe.d/lava-modules.conf`
   - `lava-dispatcher-host`: `/etc/lava-dispatcher-host/lava-docker-worker`,
     `/etc/modules-load.d/lava-dispatcher-host-modules.conf`
   - `lava-server`: `/etc/apache2/sites-available/lava-server.conf`,
     `/etc/lava-server/env.yaml`, `/etc/lava-server/lava-celery-worker`,
     `/etc/lava-server/lava-publisher`,
     `/etc/lava-server/lava-scheduler`,
     `/etc/lava-server/lava-server-gunicorn`

Seluruh path `backup[]` sudah diverifikasi ada di hasil `package_*`.

## Layanan dan konfigurasi

- Paket tidak menjalankan skrip post-install dan **tidak mengaktifkan unit
  systemd**. Unit systemd bawaan upstream tetap dipasang sebagai referensi di
  `/usr/lib/systemd/system/` (`lava-coordinator.service`,
  `lava-worker.service`, `lava-dispatcher-host.service`,
  `lava-dispatcher-host.socket`, `lava-docker-worker.service`,
  `lava-docker-worker@.service`, `lava-server-gunicorn.service`,
  `lava-celery-worker.service`, `lava-publisher.service`,
  `lava-scheduler.service`). Untuk Artix/runit, admin harus membuat skrip
  service runit sendiri; jangan memakai `systemctl enable`.
- Setup awal server (database, konfigurasi `/etc/lava-server/`) dapat memakai
  helper upstream `/usr/share/lava-server/postinst.py` dengan opsi
  `--config/--no-config`, `--db/--no-db`, `--fixup/--no-fixup` (default:
  config aktif, database dicek otomatis bila PostgreSQL dapat dihubungi,
  fixup aktif). Tinjau isi skrip dan siapkan PostgreSQL sebelum menjalankannya.
- Ikuti dokumentasi upstream:
  https://lava.readthedocs.io/en/latest/admin/basic-tutorials/instance/install.html
- Konfigurasi yang tercantum di `backup[]` harus digabung manual bila muncul
  `.pacnew` setelah upgrade.

## Build, check, dan validasi

- `makedepends`: `python`, `python-setuptools`, `python-setuptools-scm`.
- `checkdepends`: seluruh dependensi Python test yang tersedia di repo target
  (lihat `.SRCINFO`), termasuk `python-more-itertools`, `python-pexpect`,
  `python-pyzmq`, `python-whitenoise`, dan paket baru
  `python-djangorestframework-filters`, `python-drf-extensions`,
  `python-tap-py`; `gunicorn` dan `python-django-auth-ldap` tidak dibutuhkan
  untuk check sehingga tidak dimasukkan.
- `check()` mengimpor `lava_common.yaml`, `lava_dispatcher.runner`,
  `lava_dispatcher_host.docker_worker`, `lava_results_app`,
  `lava_scheduler_app`, `lava_rest_app`, `lava_server` dengan Django settings
  `lava_server.settings.dev`, lalu menjalankan `manage.py check`.
  Hasil simulasi (Django `5.2.14`):
  `LAVA import check passed with Django 5.2.14` dan
  `System check identified no issues (0 silenced).`
- Simulasi `package_*` untuk keenam paket lolos; tidak ada duplikat path
  antar-paket; egg-info hanya ada di `lava-common`; mode `lava.pub` `0644`;
  unit gunicorn memakai `/usr/bin/gunicorn`; blok `invoke-rc.d` sudah hilang;
  seluruh `backup[]` ada.
- Checksum, `bash -n`, `makepkg --printsrcinfo`, dan `.SRCINFO` cocok.
- Belum ada build `makepkg` nyata di CachyOS/Artix, uji instalasi, atau uji
  layanan/database/runit. Karena itu `lava` masih ditunda dan belum masuk
  `netinstall-applications.yaml`.
