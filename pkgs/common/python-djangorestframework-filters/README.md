# python-djangorestframework-filters

Paket Python `djangorestframework-filters` `1.0.0.dev2` untuk Atelier
Workstation (`atelier-common`, `any`). Paket **tidak ada di AUR/repo resmi**;
dibuat baru dari sdist PyPI untuk dependency closure `lava-server`.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | djangorestframework-filters — https://github.com/philipn/django-rest-framework-filters |
| Rilis | `1.0.0.dev2` (sdist PyPI) |
| Berkas sumber | `djangorestframework-filters-1.0.0.dev2.tar.gz` (top-level `djangorestframework-filters-1.0.0.dev2/`) |
| SHA-256 | `ef84527e3427434d54228825b53a35098c8633c1e77b71d06b79597b749ea3f2` |
| Lisensi | `MIT` (`LICENSE` disertakan di sdist) |
| Patch | Tidak ada |

Catatan penamaan:

- Nama distribusi PyPI: `djangorestframework-filters`; modul import:
  `rest_framework_filters`.
- Nama paket Arch/Atelier: `python-djangorestframework-filters` (dengan
  `framework`), **berbeda** dari paket repo resmi
  `python-django-rest-framework` yang menyediakan `rest_framework`.

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/lib/python3.14/site-packages/rest_framework_filters/` | Modul filter untuk Django REST Framework |
| `/usr/lib/python3.14/site-packages/djangorestframework_filters-1.0.0.dev2.dist-info/` | Metadata wheel |
| `/usr/share/licenses/python-djangorestframework-filters/LICENSE` | Teks lisensi MIT |

## Dependensi

- Runtime (`depends`):
  - `python`
  - `python-django-filter` — menyediakan `django_filters`; memenuhi
    `django-filter>=2.0`
  - `python-django-rest-framework` — menyediakan `rest_framework`; memenuhi
    `djangorestframework` tanpa batas versi
- Build (`makedepends`): `python-build`, `python-installer`,
  `python-setuptools`, `python-wheel`.
- Tidak ada `optdepends`.

## Build, check, dan package

- `build()`: `python -m build --wheel --no-isolation` (setup.cfg/setuptools).
- `check()`: mengonfigurasi Django minimal dengan `INSTALLED_APPS` berisi
  `django_filters`, `rest_framework`, `rest_framework_filters`, menjalankan
  `django.setup()`, lalu `import rest_framework_filters`.
- `package()`: `python -m installer --destdir="$pkgdir" dist/*.whl` dan
  pemasangan `LICENSE`.

## Relasi closure

- `lava-server` mendeklarasikannya di `depends` (LAVA mengimpor
  `rest_framework_filters` pada aplikasi REST-nya).
- Tidak ada paket AUR yang menjadi sumber PKGBUILD ini; karena tidak tersedia
  di repo resmi, paket ini harus ikut diterbitkan ke mirror `atelier-common`
  sebelum `lava-server`/`lava` dipasang.

## Validasi

- SHA-256 sdist cocok dengan `.SRCINFO`.
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `build`/`check`/`package` di venv target (Django, django-filter,
  DRF terpasang) lolos (`SIM_OK python-djangorestframework-filters`); check
  Django + import `rest_framework_filters` berhasil.
- Top-level wheel terverifikasi: `rest_framework_filters` (+ `dist-info`).
- Belum ada build `makepkg` nyata di CachyOS/Artix atau uji endpoint REST
  LAVA penuh.
