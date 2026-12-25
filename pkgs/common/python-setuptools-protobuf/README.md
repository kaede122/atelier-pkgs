# python-setuptools-protobuf

Paket plugin setuptools `setuptools-protobuf` `0.1.13` untuk Atelier
Workstation (`atelier-common`, `any`). Paket diadaptasi dari PKGBUILD AUR
`python-setuptools-protobuf 0.1.13-1` dan dipakai terutama untuk membangun
wheel OpenHTF.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | setuptools-protobuf — https://github.com/jelmer/setuptools-protobuf |
| Rilis | `0.1.13` (tag upstream `v0.1.13`) |
| Berkas sumber | `setuptools-protobuf-0.1.13.tar.gz` (top-level `setuptools-protobuf-0.1.13/`) |
| SHA-256 | `25fe7d933fe07fa4327efb5e3b5d42ccece1917bc4aa0946b6332cf7ad35ee1c` |
| Lisensi | `Apache-2.0` (`LICENSE` upstream; metadata `pyproject.toml` `Apachev2`) |
| Patch | Tidak ada |

## Perubahan dari AUR `0.1.13-1`

1. **Source URL terpin**: arsip upstream tag `v0.1.13` diambil dari GitHub
   sebagai `setuptools-protobuf-0.1.13.tar.gz` dan diverifikasi SHA-256-nya.
2. **Lisensi SPDX dan pemasangan**: `license=('Apache-2.0')`; `LICENSE`
   dipasang ke `/usr/share/licenses/python-setuptools-protobuf/LICENSE`
   (AUR belum memasang berkas lisensi).
3. **Optdepends tidak dipaketkan**: AUR mencantumkan
   `optdepends=(python-mypy-protobuf)`, tetapi paket tersebut tidak tersedia
   di repo target/AUR yang dikonfigurasi. Fitur tersebut hanya untuk ekstra
   `mypy` (generasi typing hint); kompilasi `.proto` inti tidak memerlukannya.
4. **Check ditambahkan**: `import setuptools_protobuf`.
5. `pkgrel` dinaikkan ke `2` untuk edisi Atelier.

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/lib/python3.14/site-packages/setuptools_protobuf/` | Modul plugin dan `py.typed` |
| `/usr/lib/python3.14/site-packages/setuptools_protobuf-0.1.13.dist-info/` | Metadata wheel, termasuk entry point `distutils.commands` (`build_protobuf`, `clean_protobuf`) dan `setuptools.finalize_distribution_options` |
| `/usr/share/licenses/python-setuptools-protobuf/LICENSE` | Teks lisensi Apache-2.0 |

## Dependensi

- Runtime (`depends`): `python`, `python-setuptools`.
  - Upstream mensyaratkan `setuptools>=60.8`; `python-setuptools` di repo target
    memenuhi. `tomli` hanya untuk Python < 3.11 dan tidak relevan pada Python
    target 3.14.
- Build (`makedepends`): `python-build`, `python-installer`, `python-wheel`.
  Backend build memakai `setuptools` yang sudah tersedia dari `depends`.
- `protoc` eksternal (dari paket `protobuf`) dibutuhkan saat plugin dipakai
  untuk mengompilasi `.proto`; itu adalah dependensi pemakai plugin (OpenHTF
  mendeklarasikannya di `makedepends`), bukan dependensi paket ini.
- Tidak ada `optdepends` aktif; ekstra `mypy` membutuhkan `python-mypy-protobuf`
  yang tidak tersedia di repo target.

## Relasi closure

- Dibutuhkan saat build `openhtf` (`makedepends`) untuk mengompilasi empat
  berkas `.proto` melalui backend `setuptools-protobuf`; sudah diuji pada
  simulasi build OpenHTF.
- Bukan dependensi runtime aplikasi.

## Validasi

- SHA-256 sdist cocok dengan `.SRCINFO`.
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `build`/`check`/`package` lolos (`SIM_OK python-setuptools-protobuf`);
  wheel `setuptools_protobuf-0.1.13-py3-none-any.whl` terbentuk, entry point
  terdaftar di metadata wheel, dan `import setuptools_protobuf` berhasil.
- Dipakai dalam simulasi build OpenHTF; kompilasi protobuf OpenHTF berhasil
  dan check OpenHTF lolos.
- Belum ada build `makepkg` nyata di CachyOS/Artix atau uji generasi mypy
  (fitur tersebut memang tidak diaktifkan).
