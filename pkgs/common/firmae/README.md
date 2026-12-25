# firmae

Paket FirmAE `1.0` untuk Atelier Workstation (`atelier-common`, `x86_64`).
Source tree upstream dipasang read-only di `/opt/firmae`; wrapper
`/usr/bin/firmae` menjalankan FirmAE dari direktori state yang dapat ditulis.

## Sumber upstream

| Item | Nilai |
|---|---|
| Proyek | FirmAE — https://github.com/pr0v3rbs/FirmAE |
| Rilis | `v1.0` (tag rilis upstream) |
| Berkas sumber | `FirmAE-v1.0.tar.gz` (top-level `FirmAE-1.0/`) |
| SHA-256 | `bb92c9a477a2fd1fe0793bddfdb5b7e99c993540bd22454052d570468b51c737` |
| Lisensi | `MIT` (`LICENSE.txt` upstream) |
| Patch | Tidak ada; source tree upstream dipasang verbatim |
| Arsitektur | `x86_64` (memuat biner prebuilt `core/`: ELF x86-64 dan i386) |

## Isi paket

| Path | Keterangan |
|---|---|
| `/opt/firmae/` | Source tree FirmAE `1.0` (`core/`, `scripts/`, `analyses/`, `sources/`, `database/`, `docker-helper.py`, `run.sh`, `download.sh`, `docker-init.sh`, `firmae.config`, dll.) |
| `/usr/bin/firmae` | Wrapper Atelier (`firmae-wrapper.sh`, SHA-256 `f6dad4e9b8942d91559aac285c6951304c9bc4c4cecc1ee7eeeaba05fc144776`) |
| `/usr/share/licenses/firmae/LICENSE.txt` | Lisensi upstream |

`options=('!strip')` agar biner prebuilt di `/opt/firmae/core` tidak diubah.

## Direktori state

FirmAE upstream bekerja relatif terhadap direktori kerjanya (`firmae.config`
memakai `$(pwd)`, `docker-helper.py` me-mount direktori kerja ke
`/work/FirmAE`) dan menulis ke `scratch/`, `images/`, `binaries/`. Karena
`/opt/firmae` milik paket tidak boleh ditulis, wrapper memakai direktori
state:

- Default: `/var/lib/firmae`; dapat diganti lewat variabel `FIRMAE_STATE_DIR`.
- Pada pemakaian pertama, wrapper menyalin isi `/opt/firmae` ke state dir dan
  menulis penanda versi `.atelier-src-version` (salin ulang dilakukan bila
  versi paket berubah).
- Wrapper selalu membuat `scratch/`, `images/`, dan `binaries/`.
- `firmae --reset-state` menghapus seluruh state dir (termasuk firmware hasil
  analisis dan biner yang sudah diunduh); jalankan hanya jika yakin.

Wrapper menjalankan `cd "$STATE_DIR"` sebelum memanggil skrip upstream dan
mengubah path firmware menjadi absolut (`realpath -m`) sebelum berpindah
direktori, sehingga path relatif yang diberikan pengguna tetap mengarah ke
berkas yang dimaksud.

## Mode pemakaian

Wrapper harus dijalankan sebagai root (kecuali `--help` dan `--version`).

| Perintah | Mode | Implementasi |
|---|---|---|
| `firmae -ec <brand> <firmware>` | Docker, cek emulasi | `docker-helper.py -ec <brand> <firmware>` |
| `firmae -ea <brand> <firmware>` | Docker, cek + analisis | `docker-helper.py -ea <brand> <firmware>` |
| `firmae -r <brand> <firmware>` | Native, run emulasi | `run.sh -r <brand> <firmware>` |
| `firmae -c <brand> <firmware>` | Native, cek saja | `run.sh -c <brand> <firmware>` |
| `firmae -a <brand> <firmware>` | Native, analisis | `run.sh -a <brand> <firmware>` |
| `firmae -d <brand> <firmware>` | Native, debug | `run.sh -d <brand> <firmware>` |
| `sudo firmae --docker-init` | Bangun image Docker `fcore` | `docker-init.sh` → `docker build -t fcore ./core` |
| `sudo firmae --fetch-binaries` | Unduh biner native | `download.sh` ke `<state>/binaries/` |
| `sudo firmae --reset-state` | Hapus state dir | `rm -rf` state dir |
| `firmae --help`, `firmae --version` | Bantuan/versi | Tidak memerlukan root |

Catatan penting:

- **Konflik opsi `-c`**: `docker-helper.py` upstream juga memiliki opsi
  `-c <cmd>` (menjalankan perintah di container) dan `-s <script>`. Keduanya
  tidak diekspos wrapper karena `-c` milik wrapper adalah mode native
  "check only". Bila perlu, panggil langsung dari state dir, misalnya
  `python3 /var/lib/firmae/docker-helper.py -s <script>`.
- **Mode Docker (`-ec`/`-ea`)**: membutuhkan daemon Docker yang berjalan dan
  image `fcore` yang dibuat dengan `firmae --docker-init`. Dockerfile upstream
  memakai `FROM ubuntu:18.04`, mengunduh banyak paket APT/pip (termasuk
  Chrome dan binwalk), dan akan membuat container `--privileged` serta
  me-mount `/dev`. Proses ini membutuhkan jaringan dan ruang disk besar.
- **Mode native (`-r`/`-c`/`-a`/`-d`)**: membutuhkan PostgreSQL yang berjalan
  (upstream memakai host `127.0.0.1`, database `firmware`, user `firmadyne`
  secara default), QEMU, dan biner di `<state>/binaries/` yang dapat diunduh
  dengan `firmae --fetch-binaries` (26 URL dari rilis GitHub; membutuhkan
  `wget` dan jaringan). Skema database ada di
  `/opt/firmae/database/schema`; skrip `install.sh`/`init.sh` upstream adalah
  untuk Ubuntu dan tidak dijalankan otomatis oleh paket.

## Dependensi

Wajib (`depends`):

- `bash`, `coreutils`, `grep`, `procps-ng` — skrip wrapper/upstream.
- `docker` — mode Docker dan container `fcore` (upstream juga mengandalkan
  Docker untuk alur utama).
- `python`, `python-coloredlogs`, `python-psycopg2` — `docker-helper.py`
  mengimpor `coloredlogs` dan `scripts/util.py`, yang mengimpor `psycopg2` di
  level modul, sehingga keduanya juga dibutuhkan di mode Docker.
- `grep`, `coreutils`, `bash` juga dipakai `download.sh`/`run.sh`.

Opsional (`optdepends`):

- Database & QEMU native: `postgresql`, `qemu-system-arm`,
  `qemu-system-mips`, `qemu-system-x86`, `qemu-img`, `fakeroot`.
- Pengunduh biner: `wget`.
- Ekstraksi/analisis firmware: `binwalk` (BlackArch atau extra),
  `bridge-utils` (BlackArch), `vlan` (BlackArch), `net-tools`, `iproute2`,
  `iputils`, `tcpdump`, `nmap`, `bc`, `curl`, `util-linux`,
  `multipath-tools`, `squashfs-tools`.

Audit dependensi (2026-12-18): semua `depends` dan `optdepends` ditemukan di
repo target/BlackArch/Atelier (`pacman -Si`); tidak ada yang hilang.

## Keamanan dan batasan

- FirmAE menjalankan firmware yang tidak dipercaya dengan akses root, network
  namespace/container `--privileged`, dan akses `/dev`. Jalankan hanya di
  host/VM laboratorium yang terisolasi dan tidak menyimpan data sensitif.
- Upstream menyatakan diuji pada Ubuntu 18.04. Pemetaan dependensi Arch/Artix
  sudah disiapkan, tetapi eksekusi emulasi penuh di target belum diuji karena
  membutuhkan biner kernel, image Docker, dan firmware contoh.
- Tidak ada service systemd/runit, user khusus, atau konfigurasi global yang
  dibuat paket.

## Validasi

- Checksum tarball dan wrapper cocok dengan `.SRCINFO`.
- `bash -n` wrapper lolos; `firmae --help` dan `firmae --version` berfungsi
  tanpa root.
- Simulasi `package()` lolos; isi paket sesuai daftar di atas.
- Belum ada build `makepkg` nyata di target maupun uji emulasi firmware;
  paket masih ditunda.
