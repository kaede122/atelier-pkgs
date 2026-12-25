# python-drf-extensions

Paket Python `drf-extensions` `0.8.0` untuk Atelier Workstation
(`atelier-common`, `any`). Paket diadaptasi dari PKGBUILD AUR
`python-drf-extensions 0.8.0-1` (Ben Copeland) untuk dependency closure
`lava-server`.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | drf-extensions — https://github.com/chibisov/drf-extensions |
| Rilis | `0.8.0` |
| Berkas sumber | `drf_extensions-0.8.0.tar.gz` (sdist PyPI, top-level `drf_extensions-0.8.0/`) |
| SHA-256 | `c3f27bca74a2def53e8454a5c7b327595195df51e121743120b2f51ef5a52aaa` |
| Lisensi | `MIT` (teks `LICENSE` upstream) |
| Patch | Tidak ada |

Catatan lisensi: `setup.py` upstream menulis `license='BSD'`, tetapi berkas
`LICENSE` berisi teks MIT (Copyright 2013 Gennady Chibisov); AUR juga memakai
`MIT`. PKGBUILD mengikuti teks `LICENSE`.

## Perubahan dari AUR `0.8.0-1`

1. **Source URL terpin**: tarball sdist (SHA-256 sama dengan AUR) diambil dari
   URL PyPI sebagai `drf_extensions-0.8.0.tar.gz`.
2. **Check diperketat**: `check()` tetap mengonfigurasi Django dengan
   `rest_framework` dan `rest_framework_extensions`, menjalankan
   `django.setup()`, lalu mengimpor `rest_framework_extensions.mixins`,
   `routers`, dan `cache.decorators`.
3. **Lisensi dipasang**: `LICENSE` ke
   `/usr/share/licenses/python-drf-extensions/LICENSE` (SPDX `MIT`).
4. `pkgrel` dinaikkan ke `2` untuk edisi Atelier; dependensi dan
   `makedepends` dipertahankan.

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/lib/python3.14/site-packages/rest_framework_extensions/` | Modul ekstensi DRF (mixins, routers, cache, dll.) |
| `/usr/lib/python3.14/site-packages/drf_extensions-0.8.0.dist-info/` | Metadata wheel |
| `/usr/share/licenses/python-drf-extensions/LICENSE` | Teks lisensi MIT |

## Dependensi

- Runtime (`depends`): `python`, `python-django`,
  `python-django-rest-framework`, `python-packaging`.
  - Upstream `setup.py` mendeklarasikan
    `Django>=2.2,<6.0`, `djangorestframework>=3.10.3`, `packaging>=24.1`.
  - Repo target saat audit memasok `python-django` `5.2.14`,
    `python-django-rest-framework` `3.17.1`, dan `python-packaging` yang
    memenuhi batas tersebut.
- Build (`makedepends`): `python-build`, `python-installer`,
  `python-setuptools`, `python-wheel`.
- Tidak ada `optdepends`.

## Relasi closure

- `lava-server` mendeklarasikannya di `depends` (LAVA memakai ekstensi
  `rest_framework_extensions`).
- Tidak tersedia di repo resmi; paket harus ikut diterbitkan ke mirror
  `atelier-common` sebelum `lava-server`/`lava` dipasang.

## Validasi

- SHA-256 sdist cocok dengan `.SRCINFO`.
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `build`/`check`/`package` di venv target (Django, DRF, packaging
  terpasang) lolos (`SIM_OK python-drf-extensions`); wheel
  `drf_extensions-0.8.0-py2.py3-none-any.whl` terbentuk dan check import
  berhasil.
- Top-level wheel terverifikasi: `rest_framework_extensions`
  (+ `dist-info`).
- Belum ada build `makepkg` nyata di CachyOS/Artix atau uji endpoint DRF
  LAVA penuh. Perhatikan batas upstream `Django<6.0` bila repo target kelak
  menaikkan versi Django.
