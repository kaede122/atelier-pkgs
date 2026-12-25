# python-mutablerecords

Paket Python `mutablerecords` `0.4.1` untuk Atelier Workstation
(`atelier-common`, `any`). Paket ini **tidak ada di AUR maupun repo resmi**
dan dibuat baru dari rilis sdist PyPI untuk melengkapi dependency closure
OpenHTF.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | mutablerecords — https://github.com/chainreactionmfg/mutablerecords |
| Rilis | `0.4.1` (sdist PyPI) |
| Berkas sumber | `mutablerecords-0.4.1.tar.gz` (top-level `mutablerecords-0.4.1/`) |
| SHA-256 sdist | `be54b2688c87126866fc52414bd1f10d6e2943f79bf92665fec95399252108b4` |
| Berkas lisensi | `LICENSE` dari repository upstream |
| SHA-256 lisensi | `29d19f1ab9b74c3841d9f7f9f3f3f478b9dabcdd6a62de3fefd34aba47ac15c5` |
| Lisensi | `Apache-2.0` |
| Patch | Tidak ada |

Sdist PyPI `0.4.1` tidak menyertakan berkas lisensi. Sesuai metadata
`PKG-INFO`/`setup.py` (`Apache 2.0`), teks lisensi diambil dari repository
GitHub upstream dan ikut diverifikasi checksum-nya di `source=()`.

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/lib/python3.14/site-packages/mutablerecords/` | Modul `__init__.py` dan `records.py` |
| `/usr/lib/python3.14/site-packages/mutablerecords-0.4.1.dist-info/` | Metadata wheel |
| `/usr/share/licenses/python-mutablerecords/LICENSE` | Teks Apache-2.0 |

## Dependensi

- Runtime (`depends`): `python`.
- Build (`makedepends`): `python-build`, `python-installer`, `python-setuptools`,
  `python-wheel`.
- Tidak ada `optdepends`; upstream tidak mendeklarasikan dependensi runtime
  tambahan. `pypandoc` hanya dipakai `setup.py` secara opsional saat build
  (fallback ke Markdown bila tidak ada), tidak diperlukan untuk wheel.

## Build, check, dan package

- `build()`: `python -m build --wheel --no-isolation` (backend setuptools).
- `check()`: `PYTHONPATH="$PWD" python -c "import mutablerecords"`.
- `package()`: memasang wheel dengan
  `python -m installer --destdir="$pkgdir" dist/*.whl`, lalu lisensi ke
  `/usr/share/licenses/python-mutablerecords/LICENSE`.
- `options=('!strip')` agar wheel Python tidak diubah.

## Relasi closure

- Dibutuhkan runtime oleh `openhtf` (`mutablerecords>=0.4.1`), yang juga
  dideklarasikan `openhtf` di `depends`.
- Tidak ada paket AUR yang menjadi sumber PKGBUILD ini.

## Validasi

- SHA-256 sdist dan `LICENSE` cocok dengan `.SRCINFO`.
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `build`/`check`/`package` memakai venv berisi dependensi repo
  target lolos: wheel `mutablerecords-0.4.1-py3-none-any.whl` terbentuk,
  `import mutablerecords` berhasil, dan simulasi `package()` selesai
  (`SIM_OK python-mutablerecords`).
- Top-level wheel terverifikasi sebagai `mutablerecords` (+ `dist-info`),
  tanpa berkas lain yang tidak diinginkan.
- Belum ada build `makepkg` nyata di CachyOS/Artix; paket tersedia untuk
  melengkapi closure OpenHTF.
