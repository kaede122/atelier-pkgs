# atelier-config-zsh

Template konfigurasi Zsh dari **Nuroneko 1.1.1**, dipisahkan dari paket `atelier-config-shell`. Berkas `.zshrc` mengikuti konfigurasi Zsh Atelier yang berjalan di host pengujian, dengan tambahan payload Oh My Zsh, Powerlevel10k, preset `.p10k.zsh`, dan plugin `zsh-history-substring-search`.

Paket ini sudah dipindahkan dari staging ke **`packages/common/atelier-config-zsh`**. Nama common lama untuk placeholder Zsh sudah tidak ada, sehingga paket ini menggantikan posisi tersebut di kanal `atelier-common`. Paket belum dimasukkan ke `packages/artix/` maupun `netinstall-applications.yaml`.

## Isi paket

- `.zshrc` (konfigurasi Zsh Atelier default)
- `.p10k.zsh` (preset Powerlevel10k hasil wizard, dimuat hanya saat tema Powerlevel10k dipilih)
- `.oh-my-zsh/` (payload Oh My Zsh):
  - inti `oh-my-zsh.sh`, `lib/`, `themes/`, dan `tools/`
  - `custom/plugins/zsh-autosuggestions/`
  - `custom/plugins/zsh-history-substring-search/` (v1.1.0)
  - `custom/plugins/zsh-syntax-highlighting/`
  - `custom/themes/atelier.zsh-theme`
  - `custom/themes/powerlevel10k/`
  - `custom/themes/aiko.zsh` (palet `zsh-syntax-highlighting`)

Template dipasang di:

```text
/usr/share/atelier/configs/zsh/
```

Payload `.oh-my-zsh` disimpan sebagai arsip `oh-my-zsh.tar.zst` agar `makepkg` dapat memvalidasi checksum tanpa mendaftarkan ratusan berkas satu per satu. Direktori `.oh-my-zsh/` di direktori paket tetap menjadi sumber yang dapat diedit; arsip adalah turunannya.

## Pemasangan manual

Paket ini tidak menulis `$HOME`, `/etc`, atau direktori pengguna lain saat dipasang. Salin template secara manual setelah meninjau isinya:

```bash
find /usr/share/atelier/configs/zsh/ -type f
cp -a /usr/share/atelier/configs/zsh/. "$HOME/"
```

Perintah di atas menyalin `.zshrc` ke `~/.zshrc`, `.p10k.zsh` ke `~/.p10k.zsh`, dan seluruh `.oh-my-zsh` ke `~/.oh-my-zsh`.

> **Peringatan:** backup `~/.zshrc`, `~/.p10k.zsh`, dan `~/.oh-my-zsh` lama sebelum menyalin. Helper `atelier-config-apply` belum tersedia.

## Memilih prompt

`.zshrc` memakai tema `atelier` di terminal grafis dan `ys` di virtual console Linux. Tema `atelier` memakai Nerd Font di GUI dan ASCII di TTY.

Untuk memakai Powerlevel10k, ubah `ZSH_THEME` menjadi:

```zsh
ZSH_THEME="powerlevel10k/powerlevel10k"
```

`.zshrc` hanya memuat `~/.p10k.zsh` ketika tema tersebut dipilih, sehingga preset Powerlevel10k tidak menimpa prompt ASCII di TTY.

Palet `aiko.zsh` untuk `zsh-syntax-highlighting` tersedia di `~/.oh-my-zsh/custom/themes/aiko.zsh`. Palet ini tidak dimuat otomatis oleh `.zshrc`; source secara manual setelah blok `zsh-syntax-highlighting` bila warnanya diinginkan:

```zsh
source "$ZSH_CUSTOM/themes/aiko.zsh"
```

## Pencarian riwayat substring

`.zshrc` memuat `zsh-history-substring-search` setelah `zsh-syntax-highlighting` (sesuai urutan resmi plugin) dan mengikat tombol panah Atas/Bawah melalui `terminfo[kcuu1]`/`terminfo[kcud1]` untuk mode `emacs` dan `viins`, dengan fallback `^[[A`/`^[[B`.

Ketik sebagian kata dari perintah lama lalu tekan panah Atas untuk mencari entri riwayat yang mengandung substring tersebut. Plugin ini tidak diaktifkan lewat array `plugins=()` Oh My Zsh; `.zshrc` memuatnya langsung dari `$ZSH_CUSTOM/plugins/zsh-history-substring-search/`.

## Memperbarui arsip Oh My Zsh

Setelah mengubah isi `.oh-my-zsh/`, buat ulang arsip deterministik dan sinkronkan checksum/metadata:

```bash
cd packages/common/atelier-config-zsh
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - .oh-my-zsh \
  | zstd -q -19 -T0 -f -o oh-my-zsh.tar.zst
updpkgsums
makepkg --printsrcinfo > .SRCINFO
cp .SRCINFO .SRCINFO.atelier
```

## Komponen terkait

- `zsh` (wajib, `depends`)
- Opsional: `fastfetch` (welcome card/profil), `neofetch` (perintah `neo`/`neofetch` untuk Kitty/Ghostty; terminal lain ditolak), `yazi` (fungsi `y`), `git` (alias), dan `wget` (pembungkus HSTS XDG)

`zsh-autosuggestions`, `zsh-history-substring-search`, dan `zsh-syntax-highlighting` sudah dibundel di `.oh-my-zsh/custom/plugins/`, sehingga tidak dicantumkan sebagai `optdepends`.

## Catatan

- `starship` sengaja dihapus dari template ini (tidak ada `.config/starship.toml` maupun inisialisasi `starship` di `.zshrc`).
- `.zshrc` mengatur `ZSH_THEME` (`ys` di TTY, `atelier` di terminal grafis), merutekan profil Fastfetch serta tampilan otomatis (welcome card di Kitty/Ghostty, ASCII Artix di terminal lain/TTY; `ATELIER_FASTFETCH_DISABLE=1` untuk menonaktifkan), menyediakan perintah `neo`/`neofetch` untuk Neofetch dengan crest Atelier (hanya Kitty/Ghostty; terminal lain menolak dengan pesan `command not found except using Kitty/Ghostty.`), memuat plugin melalui `ZSH_CUSTOM`, menambahkan `$HOME/.local/bin` ke `PATH`, serta menyediakan hook generik yang memuat `/usr/share/atelier/shell.d/*.sh` lalu `~/.config/atelier/shell.d/*.sh`.
- Pembungkus Runit `systemctl`/`journalctl` dan blok penyimpanan pengembangan pribadi `CARGO_HOME`/`CARGO_TARGET_DIR` (`/Data/Cargo/Linux/...`) sudah dihapus dari `.zshrc`. Pembungkus Runit untuk Artix disediakan oleh paket `atelier-config-runit-shell`; kebutuhan environment pribadi dapat diletakkan di snippet pengguna `~/.config/atelier/shell.d/`.
- `.zshrc` berbeda dari `.zshrc` host aktif pada blok pemuatan `zsh-history-substring-search` dan penyesuaian urutan komentar syntax-highlighting.
- `.p10k.zsh` berasal dari wizard Powerlevel10k pada 15 November 2026.
- Plugin `zsh-history-substring-search` berasal dari commit `400e58a87f72ecec14f783fbd29bc6be4ff1641c` (tag `v1.1.0`); berkas yang dipasang: `zsh-history-substring-search.zsh`, `zsh-history-substring-search.plugin.zsh`, `README.md`, dan `.gitignore`.
- Tidak ada penulisan ke `$HOME` saat pemasangan paket.
- Metadata lisensi memuat `MIT` (Nuroneko, Oh My Zsh, Powerlevel10k, zsh-autosuggestions) dan `BSD` (zsh-syntax-highlighting, zsh-history-substring-search). Berkas lisensi pihak ketiga dipertahankan di dalam `.oh-my-zsh/custom/` (plugin `zsh-history-substring-search` memuat teks lisensi 3-clause BSD di header skrip karena upstream tidak menyediakan berkas `LICENSE` terpisah).

## Lisensi

Berasal dari proyek [Nuroneko](https://github.com/AikoAii/nuroneko) oleh Aiko (MIT License).
Berkas `LICENSE` upstream disertakan di `/usr/share/licenses/atelier-config-zsh/LICENSE`.
