# python-tap-py

Paket Python `tap.py` `3.2.1` untuk Atelier Workstation (`atelier-common`,
`any`). Paket **tidak ada di AUR/repo resmi**; dibuat baru dari sdist PyPI
untuk dependency closure `lava-server`.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | tap.py — https://github.com/python-tap/tappy |
| Rilis | `3.2.1` (sdist PyPI `tap_py-3.2.1.tar.gz`) |
| Berkas sumber | `tap_py-3.2.1.tar.gz` (top-level `tap_py-3.2.1/`) |
| SHA-256 | `d03c9e6af0a56fad994f1c69f14041e676811d73eeeef20bf4077c43d621d608` |
| Lisensi | `BSD-2-Clause` (teks `LICENSE`: dua klausa; metadata `pyproject.toml` menulis `BSD`) |
| Patch | Tidak ada |

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/lib/python3.14/site-packages/tap/` | Modul pustaka dan parser/produser/runner TAP |
| `/usr/lib/python3.14/site-packages/tap_py-3.2.1.dist-info/` | Metadata wheel, termasuk entry point console script |
| `/usr/bin/tap`, `/usr/bin/tappy` | Console script dari entry point `tap.main:main` |
| `/usr/share/licenses/python-tap-py/LICENSE` | Teks lisensi BSD-2-Clause |

`pyproject.toml` mendeklarasikan dua console script, `tap` dan `tappy`, yang
keduanya mengarah ke `tap.main:main`. Pada simulasi berbasis venv, installer
menaruh script di direktori `bin` venv (artefak simulasi); pada build
`makepkg` dengan Python sistem, script terpasang di `/usr/bin`.

## Dependensi

- Runtime (`depends`): `python` (upstream `dependencies = []`).
- Opsional (`optdepends`), sesuai ekstra upstream `yaml`:
  - `python-more-itertools` — dukungan TAP version 13
  - `python-yaml` — dukungan TAP version 13 (`PyYAML>=5.1`)
- Build (`makedepends`): `python-build`, `python-hatchling`,
  `python-installer`, `python-wheel` (backend Hatchling).
- Kedua `optdepends` tersedia di repo target dan tidak dijadikan hard
  dependensi karena upstream menempatkannya sebagai ekstra `yaml`.

## Build, check, dan package

- `build()`: `python -m build --wheel --no-isolation`.
- `check()`: `PYTHONPATH="$PWD" python -c "import tap"`.
- `package()`: `python -m installer --destdir="$pkgdir" dist/*.whl`, lalu
  `LICENSE`.

## Relasi closure

- `lava-server` mendeklarasikannya di `depends` (`python-tap-py`, modul
  `tap`).
- Karena tidak tersedia di repo resmi/AUR, paket harus ikut diterbitkan ke
  mirror `atelier-common` sebelum `lava-server`/`lava` dipasang.

## Validasi

- SHA-256 sdist cocok dengan `.SRCINFO` (termasuk `license = BSD-2-Clause`
  setelah regenerasi `.SRCINFO`).
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `build`/`check`/`package` di venv target lolos
  (`SIM_OK python-tap-py`); wheel `tap_py-3.2.1-py3-none-any.whl` terbentuk
  dan `import tap` berhasil.
- Top-level wheel terverifikasi: `tap` (+ `dist-info`), dengan entry point
  console script `tap`/`tappy`; output file script pada simulasi venv
  terkonfirmasi.
- Belum ada build `makepkg` nyata di CachyOS/Artix atau uji eksekusi
  `tap`/`tappy` terhadap suite TAP nyata.
