# openhtf

Paket OpenHTF `1.6.3` untuk Atelier Workstation (`atelier-common`, `any`).
Dibangun sebagai wheel Python dari sdist PyPI, dengan satu patch lokal untuk
menyesuaikan deklarasi dependensi dengan repo target.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | OpenHTF — https://github.com/google/openhtf |
| Rilis | `1.6.3` (sdist PyPI resmi) |
| Berkas sumber | `openhtf-1.6.3.tar.gz` (top-level `openhtf-1.6.3/`) |
| SHA-256 | `2e97241b3a5d4c674573a604e8dedf4bc6a287522f428c67eed23e0ba4373712` |
| Lisensi | `Apache-2.0` (`LICENSE` upstream) |
| Patch lokal | `0001-relax-upstream-dependencies.patch` (SHA-256 `7aba52f2a08f81b34d0a0659b8510122c97c09004d2c7eaa57229edb35d38a2a`) |

Sdist PyPI dipilih karena merupakan artefak rilis resmi yang sudah memuat
metadata build dan aset web GUI (`openhtf/output/web_gui/dist/`, 8 berkas).

## Perubahan lokal (patch)

Patch `0001-relax-upstream-dependencies.patch` mengubah `pyproject.toml`:

1. **Menghapus `contextlib2>=21.6.0` dari `dependencies`.**
   - Audit isi source dan test upstream: `contextlib2` hanya muncul di
     `pyproject.toml`, `PKG-INFO`/`openhtf.egg-info`; tidak ada satu pun
     `import contextlib2` di kode `openhtf/` maupun test.
   - Paket `python-contextlib2` tidak tersedia di repo target/AUR yang
     dikonfigurasi; karena tidak dipakai, deklarasi ini dihapus agar closure
     tetap dapat diinstal.
2. **Melonggarkan `tornado==6.5.8` menjadi `tornado>=6.5.8`.**
   - Repo target memasok `python-tornado` `6.6.2-1` (per 2026-12-18), sehingga
     pin tepat `==6.5.8` membuat paket tidak dapat diinstal.
   - `check()` dijalankan dengan `tornado 6.6.2` dan lulus; `sockjs-tornado`
     yang dipakai OpenHTF mendukung seri Tornado 6.x.

Tidak ada perubahan kode aplikasi.

## Dependensi

Runtime (`depends`):

| Dependensi upstream | Penyedia di Atelier |
|---|---|
| `attrs>=19.3.0` | `python-attrs` |
| `colorama>=0.4.6` | `python-colorama` |
| `inflection>=0.5.1` | `python-inflection` |
| `google-auth>=1.34.0` | `python-google-auth` |
| `mutablerecords>=0.4.1` | `python-mutablerecords` (paket baru di `common/`, dari PyPI; tidak ada di AUR/repo) |
| `protobuf>=5.28.2` | `python-protobuf` |
| `PyYAML>=6.0.2` | `python-yaml` |
| `pyOpenSSL>=17.1.0` | `python-pyopenssl` |
| `requests>=2.27.1` | `python-requests` |
| `sockjs_tornado>=1.0.7` | `python-sockjs-tornado` (paket baru di `common/`, adaptasi AUR 1.0.7-4) |
| `tornado>=6.5.8` | `python-tornado` |
| `typing_extensions>=4.12.2` | `python-typing_extensions` |

Catatan audit:

- `pyOpenSSL` tidak diimpor langsung oleh kode OpenHTF, tetapi dideklarasikan
  upstream dan tersedia di repo target; dependensi dipertahankan.
- `python-protobuf` di repo memasok runtime; `protobuf` (paket terpisah)
  memasok `protoc` untuk build.

Build (`makedepends`): `protobuf` (`protoc`), `python-build`,
`python-installer`, `python-setuptools`, `python-setuptools-protobuf`
(paket baru di `common/`, menyediakan backend `setuptools-protobuf` untuk
mengompilasi 4 berkas `.proto` OpenHTF), `python-wheel`.

Opsional (`optdepends`, extras upstream; tidak diaktifkan otomatis):

- `usb_plugs`: `python-libusb1` (extra), `python-m2crypto` (BlackArch).
- `update_units`: `python-xlrd` (extra).
- `serial_collection_plug`: `python-pyserial` (extra).
- `examples`: `python-pandas` (extra).

Audit 2026-12-18: seluruh `depends`, `makedepends`, dan `optdepends` di atas
tersedia di repo target/BlackArch/Atelier; tidak ada paket hilang.
`protoc` tersedia dari paket `protobuf` (36.2).

## Build dan check

- `build()`: `python -m build --wheel --no-isolation`.
- `check()`: mengekstrak wheel hasil build ke direktori sementara dan
  mengimpor `openhtf`, `openhtf.output.servers.dashboard_server.DashboardServer`,
  dan `openhtf.output.servers.web_gui_server.WebGuiServer` dengan
  `PYTHONPATH` diarahkan ke hasil ekstrak wheel (bukan source checkout).
  Hasil simulasi: `OpenHTF import check passed`.
- Wheel yang dihasilkan juga memuat aset `openhtf/output/web_gui/dist/` dan
  modul `bin`, `examples`, `pylint_plugins`, `test` di top-level. Daftar
  berkasnya identik dengan wheel `openhtf-1.6.3` dari PyPI upstream; tidak ada
  modul upstream yang dihapus.
- `package()`: memasang wheel dengan `python -m installer --destdir="$pkgdir"`
  dan lisensi ke `/usr/share/licenses/openhtf/LICENSE`.

## Validasi

- Checksum tarball, patch, dan `.SRCINFO` cocok.
- `bash -n` dan `makepkg --printsrcinfo` lolos.
- Simulasi `prepare`/`build`/`check`/`package` lolos di lingkungan venv
  berisi dependensi repo; `!strip` diterapkan.
- Simulasi memakai venv uji (bukan chroot Arch/Artix bersih); `makepkg` nyata
  di target dan uji fungsi OpenHTF dengan perangkat keras belum dilakukan.
  Paket masih ditunda.

## Pemakaian

OpenHTF adalah pustaka Python; paket tidak memasang skrip CLI. Gunakan
`import openhtf` dari Python sistem. Tidak ada file di `/etc` atau home
pengguna.
