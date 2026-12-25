# python-django-auth-ldap

Paket Python `django-auth-ldap` `5.3.0` untuk Atelier Workstation
(`atelier-common`, `any`). Paket diadaptasi dari PKGBUILD AUR
`python-django-auth-ldap 5.3.0-1` (Michał Wojdyła) untuk backend autentikasi
LDAP Django (opsional untuk LAVA server).

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | django-auth-ldap — https://github.com/django-auth-ldap/django-auth-ldap |
| Rilis | `5.3.0` |
| Berkas sumber | `django-auth-ldap-5.3.0.tar.gz` (arsip tag GitHub `5.3.0`, top-level `django-auth-ldap-5.3.0/`) |
| SHA-256 | `e0dd4138db639371787b2a51a346105fd6ba0dbdf50eb48ec3be36547fa58e8e` |
| Lisensi | `BSD-2-Clause` (teks `LICENSE` upstream) |
| Patch | Tidak ada |

Catatan lisensi: metadata AUR lama menulis `LGPL`, tetapi berkas `LICENSE`
upstream adalah teks dua-klausa BSD (Copyright 2009 Peter Sagerson). PKGBUILD
Atelier memakai `BSD-2-Clause` sesuai berkas lisensi.

## Perubahan dari AUR `5.3.0-1`

1. **Source URL terpin**: arsip source `django-auth-ldap-5.3.0.tar.gz` diambil
   dari arsip tag GitHub `5.3.0` dan checksum-nya diverifikasi SHA-256.
2. **Lisensi SPDX dan pemasangan**: `BSD-2-Clause`; `LICENSE` dipasang ke
   `/usr/share/licenses/python-django-auth-ldap/LICENSE`.
3. **Build dependencies eksplisit**: `python-setuptools` ditambahkan ke
   `makedepends` (selain `python-setuptools-scm`) karena backend build
   `setuptools.build_meta` membutuhkannya; `python-build`,
   `python-installer`, `python-wheel` tetap ada.
4. **Versi build eksplisit**: `SETUPTOOLS_SCM_PRETEND_VERSION="$pkgver"`
   diset di `build()` agar `setuptools_scm` dapat menentukan versi dari arsip
   tanpa metadata git.
5. **Check ditambahkan**: `import django_auth_ldap`.
6. `pkgrel` dinaikkan ke `2` untuk edisi Atelier.

`depends` tidak diubah dari AUR.

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/lib/python3.14/site-packages/django_auth_ldap/` | Backend, config, dan `version.py` hasil generate build |
| `/usr/lib/python3.14/site-packages/django_auth_ldap-5.3.0.dist-info/` | Metadata wheel |
| `/usr/share/licenses/python-django-auth-ldap/LICENSE` | Teks lisensi BSD-2-Clause |

## Dependensi

- Runtime (`depends`): `python`, `python-django`, `python-ldap`.
  - Upstream `pyproject.toml` mensyaratkan `Django>=4.2` dan
    `python-ldap>=3.1`; repo target memasok `python-django` `5.2.14` dan
    `python-ldap` `3.4.8`.
- Build (`makedepends`): `python-build`, `python-installer`,
  `python-setuptools`, `python-setuptools-scm`, `python-wheel`.
- Tidak ada `optdepends`.

## Relasi closure

- `lava-server` mencantumkannya di `optdepends` (`python-django-auth-ldap`)
  untuk backend autentikasi LDAP; tidak diwajibkan untuk instalasi LAVA
  standar.
- Karena tidak tersedia di repo resmi, paket harus tersedia di mirror
  `atelier-common` bila fitur LDAP LAVA atau pemakaian langsung diinginkan.

## Validasi

- SHA-256 sdist cocok dengan `.SRCINFO`.
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `build`/`check`/`package` di venv target (Django & python-ldap
  terpasang) lolos (`SIM_OK python-django-auth-ldap`); wheel
  `django_auth_ldap-5.3.0-py3-none-any.whl` terbentuk dan check import
  berhasil.
- Top-level wheel terverifikasi: `django_auth_ldap` (+ `dist-info`).
- Belum ada build `makepkg` nyata di CachyOS/Artix atau uji autentikasi
  terhadap server LDAP nyata.
