# python-sockjs-tornado

Paket `sockjs-tornado` `1.0.7` untuk Atelier Workstation
(`atelier-common`, `any`). Paket adalah adaptasi dari PKGBUILD AUR
`python-sockjs-tornado 1.0.7-4` (Razer) agar dapat dibangun dan diinstal dari
mirror Atelier.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | sockjs-tornado — https://github.com/mrjoes/sockjs-tornado |
| Rilis | `1.0.7` |
| Berkas sumber | `sockjs-tornado-1.0.7.tar.gz` (sdist PyPI, top-level `sockjs-tornado-1.0.7/`) |
| SHA-256 | `02ff25466b3a46b1a7dbe477340b042770ac078de7ea475a6285a28a75eb1fab` |
| Lisensi | `MIT` (`LICENSE` disertakan di sdist) |
| Patch | Tidak ada |

## Perubahan dari AUR `1.0.7-4`

1. **Source URL terpin**: tarball sdist (checksum sama dengan AUR) diambil
   dari URL PyPI sebagai `sockjs-tornado-1.0.7.tar.gz` dan diverifikasi
   SHA-256.
2. **Build PEP 517**: `python -m build --wheel --no-isolation` menggantikan
   `setup.py build`/`install`; `makedepends` disesuaikan menjadi
   `python-build`, `python-installer`, `python-setuptools`, `python-wheel`.
3. **Lisensi SPDX dan pemasangan**: `license=('MIT')`, `LICENSE` dipasang ke
   `/usr/share/licenses/python-sockjs-tornado/LICENSE`.
4. **Check ditambahkan**: `import sockjs.tornado` dijalankan di `check()`.
5. `pkgrel` dinaikkan ke `5` untuk edisi Atelier.

Perilaku runtime dan daftar dependensi tidak diubah.

## Isi paket

| Path | Keterangan |
|---|---|
| `/usr/lib/python3.14/site-packages/sockjs/` | Namespace package `sockjs`, termasuk `sockjs.tornado` dan transport-nya |
| `/usr/lib/python3.14/site-packages/sockjs_tornado-1.0.7-py3.14-nspkg.pth` | Berkas namespace package |
| `/usr/lib/python3.14/site-packages/sockjs_tornado-1.0.7.dist-info/` | Metadata wheel |
| `/usr/share/licenses/python-sockjs-tornado/LICENSE` | Teks lisensi MIT |

## Dependensi

- Runtime (`depends`): `python`, `python-tornado`.
  - Upstream mendeklarasikan `tornado>=4.0.0`; repo target memasok
    `python-tornado` `6.6.2`.
  - `python-tornado` sudah tersedia di repo resmi; tidak ada versi pin khusus
    di PKGBUILD.
- Build (`makedepends`): `python-build`, `python-installer`,
  `python-setuptools`, `python-wheel`.
- Tidak ada `optdepends`.

## Relasi closure

- Dibutuhkan runtime oleh `openhtf` (`sockjs_tornado>=1.0.7`) sebagai
  dependensi `depends` OpenHTF.
- `python-tornado` adalah dependensi repo resmi.

## Validasi

- SHA-256 sdist cocok dengan `.SRCINFO`.
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `build`/`check`/`package` di venv target lolos
  (`SIM_OK python-sockjs-tornado`); top-level wheel terverifikasi:
  `sockjs/`, `dist-info`, dan `.pth` namespace.
- `import sockjs.tornado` berhasil. Saat check di Python 3.14 muncul
  `SyntaxWarning` dari regex escape di `sockjs/tornado/transports/htmlfile.py`
  milik upstream; ini hanya peringatan dan tidak menggagalkan import/check.
- Belum ada build `makepkg` nyata di CachyOS/Artix atau uji runtime SockJS
  dengan server Tornado skala penuh.
