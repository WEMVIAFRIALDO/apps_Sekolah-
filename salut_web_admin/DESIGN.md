# DESIGN.md: Tampilan Web Admin SALUT (login + 8 halaman di balik login)

Status (diperbarui 16 November 2026): **tema "Crystal Soft" aktif di login, dashboard, dan 7 halaman lain** (students, arsip, rapor, skills, prestasi, tracer, schedules). Tema ini berupa lapisan `css/crystal.css` di atas `css/app.css` (lihat **bagian 8**). Bagian 1 sampai 7 di bawah adalah arsip keputusan **Opsi C** (tema datar navy). Aturan "datar" pada bagian 5 **sudah tidak berlaku** untuk halaman yang memuat `crystal.css`; token dasar di `app.css` tetap menjadi fondasi dan tempat kembali bila `crystal.css` dilepas.

## 1. Riwayat keputusan

1. Dua opsi diusulkan: **A "Basalt"** (basal gelap + amethyst, selaras gambar login) dan **B "Kertas & Pinus"** (terang, hijau pinus).
2. Dipilih A dengan syarat datar (tanpa glow, gradien, blur kaca). Fondasi dan dashboard dibangun.
3. Setelah melihat hasilnya, arah diubah: pengguna lebih suka suasana warna **lama** (navy gelap, biru/cyan) yang dekat dengan login dan logo, dengan **susunan dan komponen baru** dipertahankan. Hasilnya **Opsi C**: yang diganti hanya nilai token palet dan font judul; struktur HTML/CSS komponen tidak berubah.
4. (16 November 2026) Halaman login Web Admin dan aplikasi mobile dirombak dengan tema **Crystal Neon** (latar foto kampus + kristal SALUT, kartu putih melayang). Setelah itu pengguna menilai bagian dalam Web Admin **"terlalu kaku"** dan tidak menyambung dengan login.
5. Tiga arah diusulkan: **A "Crystal Soft"** (gelap, aksen violet-cyan, gradien dan sudut membulat), **B "Siang Cerah"** (terang-dulu), **C** (poles ringan, tetap datar). Dipilih **A**, dikerjakan dulu di dashboard sebagai pratinjau.
6. Pengguna memberi contoh dashboard padat data sebagai referensi tata letak. Hasil: susunan baru (6 kartu angka, filter, grafik, tabel, daftar) dengan **tema gelap tetap bawaan** dan tema terang tetap tersedia. Setelah disetujui, tema diterapkan ke 7 halaman lain.

Alasan Opsi C: palet navy/biru/cyan sudah akrab bagi guru dan admin, menyatu dengan logo SALUT dan halaman login, sementara susunan baru (hierarki dashboard, ikon SVG, tabel rapat) menyelesaikan masalah keterbacaan yang menjadi alasan rombak.

## 2. Masalah di versi lama (alasan rombak, tetap berlaku)

| Temuan | Bukti |
|---|---|
| Bentuk dan bobot seragam, glow, kaca buram | `style.css`: 10 `backdrop-filter`, 10 gradien, `--primary-glow`, radius 18-24px di hampir semua kartu |
| Emoji sebagai ikon | 92 emoji di 8 halaman |
| Gaya tersebar di HTML | 292 atribut `style="..."`, warna heksa mentah |
| Komponen didefinisikan ulang | `arsip.html` mendefinisikan ulang `.stat-card`, `.stat-icon`, `.stat-grid` |
| Variabel belum terdefinisi | `--orange` (dashboard) dan `--surface` (arsip) dipakai tanpa definisi |
| Dashboard tanpa hierarki | 5 kartu statistik identik; "Prestasi Pending" tidak lebih menonjol |

## 3. Palet Opsi C (nilai ada di token `css/app.css`, satu-satunya tempat)

> **Arsip.** Nilai di bagian ini adalah token dasar `app.css`. Halaman yang memuat `crystal.css` memakai token yang **ditimpa** (bagian 8.3). Angka rasio di bawah hanya berlaku untuk token dasar.

Prinsip: setiap warna lama diturunkan menjadi **warna solid** (bukan rgba bertingkat yang meniru kaca). Latar `#0A0F1D` dan permukaan `#111827` adalah nilai lama (`--navy-bg`, dan rgba(17,24,39) tanpa transparansi). Aksen biru `#3B82F6`/`#2563EB` dan cyan `#06B6D4` adalah nilai lama; slate untuk teks sekunder juga nilai lama (login memakai slate yang sama).

### Mode gelap (bawaan)

| Token | Nilai | Pasangan | Rasio |
|---|---|---|---|
| `--bg` | `#0A0F1D` | `--text` `#F8FAFC` di atasnya | 18,26 |
| `--surface` | `#111827` | `--text` | 16,96 |
| | | `--text-muted` `#94A3B8` | 6,92 |
| | | `--accent` `#60A5FA` (teks, tautan, ikon aktif) | 6,98 |
| | | `--cyan` `#06B6D4` | 7,31 |
| `--surface-raised` | `#1E293B` | `--text` / muted / accent / cyan | 13,98 / 5,71 / 5,75 / 6,03 |
| Tombol utama | latar `--accent-fill` `#2563EB`, teks `#FFFFFF` | | 5,17 (hover `#1D4ED8`: 6,70) |
| Badge siswa | `--accent` di atas `--accent-tint` `#192B4C` | | 5,54 |
| Badge alumni | `--cyan` di atas `--cyan-tint` `#0F3143` | | 5,61 |
| Badge sukses | `--ok` `#34D399` di atas `#12312F` | | 7,25 |
| Badge menunggu | `--warn` `#F59E0B` di atas `#312B23` | | 6,52 |
| Badge ditolak | `--danger` `#F87171` di atas `#312431` | | 5,32 |
| Garis non-teks | fokus `--accent` di atas bg / surface | | 7,52 / 6,98 (min 3) |
| | tombol `#2563EB` di atas surface | | 3,43 (min 3) |

### Mode terang

| Token | Nilai | Pasangan | Rasio |
|---|---|---|---|
| `--bg` | `#F8FAFC` | `--text` `#0F172A` | 17,06 |
| `--surface` | `#FFFFFF` | `--text` | 17,85 |
| | | `--text-muted` `#526277` | 6,23 (di atas `--surface-raised` `#F1F5F9`: 5,68) |
| | | `--accent` `#2563EB` | 5,17 (di atas raised: 4,72) |
| | | `--cyan` `#0E7490` | 5,36 |
| Tombol utama | latar `#2563EB`, teks `#FFFFFF` | | 5,17 (hover `#1D4ED8`: 6,70) |
| Badge siswa | `#2563EB` di atas `#EAF1FE` | | 4,56 |
| Badge alumni | `#0E7490` di atas `#D6F3F9` | | 4,60 |
| Badge sukses | `#047857` di atas `#DCF5EA` | | 4,78 |
| Badge menunggu | `#B45309` di atas `#FFF6DC` | | 4,66 |
| Badge ditolak | `#B91C1C` di atas `#FDE4E4` | | 5,36 |

Hasil perhitungan: **0 pasangan gagal** (batas teks 4,5; non-teks 3,0) di kedua mode. Diverifikasi dua cara: dari token (skrip hitung WCAG) dan dari DOM yang benar-benar dirender (82 teks pada dashboard di mode gelap dan terang, 0 di bawah batas).

### Warna grafik

Aturan: satu warna aksen untuk data utama, abu-abu slate untuk sisanya, warna status hanya jika kategorinya memang harus dibedakan.

| Grafik | Warna |
|---|---|
| Siswa per jurusan, daftar kampus | biru (`--chart-1`) |
| Daftar industri | cyan (`--chart-2`) |
| Distribusi pengguna | siswa biru; alumni dan guru slate (`--chart-6` dan `--chart-7`) |
| Status alumni (tracer) | **tetap dibedakan**: bekerja biru, kuliah cyan, wirausaha amber, mencari kerja merah, belum memutuskan slate (lima kategori dengan legenda teks; tidak bisa disederhanakan tanpa kehilangan keterbacaan) |
| Status prestasi | **tetap dibedakan**: pending amber, approved hijau |

Semua warna grafik >= 3:1 terhadap permukaan (terendah: slate gelap 3,73; slate kedua terang 3,42).

## 4. Font

| Peran | Font | Dipakai di |
|---|---|---|
| Judul besar (>= 16px) | **Plus Jakarta Sans** 600 | judul halaman, judul bagian, judul modal (sama dengan login) |
| Teks, tabel, form, tombol, menu, judul kartu | **IBM Plex Sans** 400/500/600 | semua yang lain |
| Angka, NISN, kode | **IBM Plex Mono** 400/500 | KPI, jumlah, NISN, nomor peringkat |

Alasan (diuji dengan merender tabel contoh berisi data asli di kedua font): di tabel padat 13px, **Plex Sans lebih terbaca**: spasi antar-kata lega, angka "1" tegas, dan semua baris muat satu baris. Plus Jakarta Sans memiliki spasi kata rapat dan huruf lebar, membuat 2 dari 5 baris membungkus (nama institusi dan kelas), tabel 3% lebih tinggi, dan "X TKJ 1" terbaca "XTKJ1". Pada ukuran judul besar kekurangan itu tidak terlihat dan ciri khasnya menyatukan dashboard dengan halaman login. Judul kartu 14px awalnya memakai Jakarta, tetapi spasi katanya menempel di layar sungguhan, maka dikembalikan ke Plex Sans.

## 5. Aturan yang dipegang

> **Digantikan sebagian (16 November 2026).** Aturan "Datar" (0 gradien, 0 glow, 0 `backdrop-filter`, 0 `!important`) dan "Token tunggal" tidak berlaku untuk `crystal.css`, yang sengaja memakai gradien, bayangan berwarna, topbar berkaca, dan sudut 18 px. Aturan lain (login dilindungi, struktur dipertahankan, gerak dilewati saat `prefers-reduced-motion`) tetap berlaku.

- **Datar:** 0 `backdrop-filter`, 0 gradien, 0 glow, 0 `!important`, 0 emoji di `app.css` dan dashboard. Bayangan hanya pada lapisan melayang (modal, drawer, toast). Overlay modal/drawer berupa scrim solid tanpa blur.
- **Token tunggal:** tidak ada heksa/rgba di luar blok token. Nilai diubah di tempat asalnya; tidak ada file CSS baru untuk Opsi C.
- **Login dilindungi:** `index.html` dan gambar login tidak disentuh; screenshot sebelum/sesudah selisih 0 piksel (375px dan 1440px). `css/style.css` tetap utuh sampai pembersihan akhir.
- **Struktur dipertahankan:** hierarki dashboard (blok "Prestasi menunggu validasi" paling menonjol, deretan angka rapat), ikon SVG satu sprite, tabel rapat + badge teks, state kosong/memuat/galat, hamburger/drawer, mode gelap/terang dengan localStorage.
- Skala: spasi basis 4px; radius menurut peran (tag 4, kontrol 6, kartu 8, modal 12); tipografi dasar 14px, tabel 13px, batas bawah 12px.
- Gerak (Motion vanilla, `motion@12.23.12`): hanya masuk halaman dan angka statistik naik; baris tabel dan modal menyusul bersama halamannya. Dilewati bila `prefers-reduced-motion`.

## 6. Bagian palet lama yang tidak bisa dipertahankan (jujur)

| Bagian lama | Alasan diganti | Penggantinya |
|---|---|---|
| Gradien tombol/aksen, gradien latar `radial-gradient`, glow `--primary-glow` | melanggar aturan datar | warna solid; tombol `#2563EB` |
| Lapisan rgba bertingkat (`--navy-surface` .85, `--navy-card` .78, `--border` .10, `--input-bg` .85) | meniru kaca | warna solid hasil perataan di atas latar navy |
| Teks putih di atas biru `#3B82F6` (tombol utama) | rasio 3,68, gagal AA | latar tombol `#2563EB` (5,17); `#3B82F6` tetap dipakai untuk grafik (4,82) |
| Cyan neon `#00F2FE` dan indigo `#6366F1`/`#818CF8` dari login | neon butuh glow; indigo termasuk ungu yang diminta diganti | cyan solid `#06B6D4`, biru |
| Mode terang lama: cyan `#0284C7` (4,10), emerald `#059669` (3,77), amber `#D97706` (3,19) sebagai teks | gagal AA di atas putih | `#0E7490` (5,36), `#047857` (5,48), `#B45309` (5,02) |
| Mode terang lama: muted `#64748B` di atas `#F1F5F9` (4,34) | gagal AA | `#526277` (5,68) |
| Garis lama putih 10% (hasil perataan `#292F3D`, abu-abu netral) | tidak ada versi solid yang sekaligus bernuansa navy | `#263248`, navy yang lebih biru dari aslinya (keputusan estetika) |
| Teks `--muted-dim` `#64748B` pada latar gelap (3,73) | gagal AA sebagai teks | tidak dipakai sebagai teks; dipakai hanya untuk grafik (>= 3) |

## 7. Rencana teknis

### 7.1 Struktur CSS

- `css/style.css`: dipakai halaman login; belum diubah. Di akhir dibersihkan sehingga hanya berisi yang dipakai `index.html`, dan aturan lama yang tidak dipakai 8 halaman dihapus dengan bukti grep dan screenshot login identik.
- `css/app.css`: token + seluruh komponen tema baru. 8 halaman memuatnya sebagai ganti `style.css`.
- `css/crystal.css` (16 November 2026): lapisan Crystal Soft, dimuat **setelah** `app.css` oleh 8 halaman. Menimpa token dan gaya komponen; tidak mengubah struktur HTML.
- Berkas JS pendukung: `js/theme-init.js` (tema tersimpan diterapkan di `<head>`), `js/motion.js` (gerak), perubahan `js/auth.js` (sprite ikon, menu, pemilih tema, drawer).

### 7.2 Urutan kerja

1. Fondasi + `dashboard.html`: **selesai**.
2. 7 halaman lain: **selesai**. Tiap halaman diuji (data tampil, form tersimpan, console bersih, 375px dan 1440px, kontras DOM).
3. Pembersihan `style.css`: **selesai** (23.269 menjadi 4.389 byte; 32 keadaan login identik 0 piksel). Komponen yang dulu didefinisikan ulang di `arsip.html` kini ada di `app.css`; variabel `--surface`, `--orange`, `--red` yatim sudah tidak dipakai. Berikutnya: keputusan penghapusan `_backup_ui/`.

### 7.3 Keterbatasan

- **MCP 21st.dev tidak aktif di sesi ini**; referensi pola dari skill `ui-ux-pro-max` dan `frontend-design`.
- `../AGENTS.md` tidak ada; yang ada `apps_sekolah/AGENTS.md` (menyebut Tailwind padahal web admin memakai CSS biasa; kode yang diikuti).

## 8. Tema "Crystal Soft" (16 November 2026)

### 8.1 Alasan
Penilaian pengguna: bagian dalam "terlalu kaku". Penyebab yang ditemukan di kode dan tampilan:

| Temuan | Akibat |
|---|---|
| Aturan datar bagian 5 (0 gradien/glow/blur, radius 8 px) | terasa seperti formulir kantor |
| Kartu angka seragam, avatar satu warna, grafik batang biru polos berkisi tebal | tidak ada hierarki dan ciri khas |
| Tombol "Promosikan ke alumni" berulang di tiap baris | tabel terasa ramai |
| Tidak ada logo atau gambar kristal di dalam | tidak menyambung dengan login |

### 8.2 Cara kerja
- `css/crystal.css` dimuat setelah `css/app.css`. Isinya: token yang ditimpa, gaya komponen, susunan dashboard, dan gaya halaman lain. **Struktur HTML tidak diubah** di tujuh halaman data.
- **Kembali ke tampilan lama:** hapus baris `<link rel="stylesheet" href="css/crystal.css">` pada halaman bersangkutan.
- `js/charts.js`: dukungan gradien batang (`gradientVars` pada dataset) dan `ChartTheme.crystal` (teks tengah donat, sumbu bersih, tooltip membulat). **Opsional**: hanya aktif bila halaman memintanya (dashboard dan tracer).
- `js/api.js`: respons 401 dari `/login` tidak dianggap sesi habis (pesan "NISN atau password salah" kini tampil), dan 401 dari `/logout` tidak memanggil `Auth.logout()` lagi.
- Gambar: `img/bg_desktop.jpg` dan `img/bg_hp.jpg` (±340 KB, salinan teroptimalkan dari gambar asli 3 MB), `img/hero_crystal.jpg` (81 KB, potongan banner dashboard).

### 8.3 Token yang berubah (mode gelap, bawaan)

| Token | Nilai | Catatan |
|---|---|---|
| `--bg` / `--surface` / `--surface-raised` | `#070B16` / `#0E1426` / `#19223D` | lebih gelap dan kebiruan dari Opsi C |
| `--line` / `--line-strong` | `#1F2A48` / `#2E3B63` | |
| `--text` / `--text-muted` | `#F8FAFC` / `#9AA8C2` | |
| `--accent` / `--accent-fill` / `--accent-tint` | `#A78BFA` / `#7C3AED` / `#241B4D` | violet menggantikan biru |
| `--cyan` / `--cyan-tint` | `#22D3EE` / `#0B3340` | cyan terang (bukan `#06B6D4`) |
| `--chart-1` sampai `--chart-5` | `#8B5CF6`, `#22D3EE`, `#F59E0B`, `#FB7185`, `#34D399` | `--chart-6` slate `#64748B` tetap |
| `--r-tag` / `--r-ctl` / `--r-card` / `--r-modal` | 8 / 12 / 18 / 22 px | sebelumnya 4 / 6 / 8 / 12 |
| `--grad` | `#7C3AED` → `#5B5BEA` → `#2563EB` | latar tombol utama |
| `--grad-line` | `#8B5CF6` → `#22D3EE` | garis hias dan bilah |

Mode terang: `--bg #F4F3FF`, `--surface #FFFFFF`, `--surface-raised #F1EFFE`, `--accent #6D28D9`, `--cyan #0E7490`, `--text-muted #566380`. Latar memakai dua cahaya radial lembut (violet kiri atas, cyan kanan bawah).

### 8.4 Kontras (diukur 16 November 2026 dengan skrip WCAG, 57 pasangan)

Awalnya **55 lulus, 2 gagal tipis**, keduanya sudah diperbaiki:

| Pasangan | Sebelum | Sesudah |
|---|---|---|
| Teks putih di tengah gradien tombol (`#6366F1`) | 4,47 | `#5B5BEA`: **5,09** |
| Lencana "Nasional" mode terang (`#B45309` di atas `#FFF1D6`) | 4,50 (tepat di batas, tidak lolos pembulatan) | `#A84C08`: **5,08** |

Ringkasan hasil sesudah perbaikan (batas teks 4,5; non-teks 3,0):

| Kelompok | Rasio |
|---|---|
| Teks utama gelap (surface / latar / raised) | 17,50 / 18,78 / 15,01 |
| Teks redup gelap (surface / raised) | 7,63 / 6,54 |
| Aksen violet sebagai teks (surface / raised / tint) | 6,73 / 5,77 / 5,76 |
| Warna status gelap (hijau, kuning, rose di atas surface) | 9,53 / 10,97 / 6,80 |
| Lencana tingkat gelap (5 jenis) | 7,72 sampai 9,74 |
| Lencana tingkat terang (5 jenis) | 4,60 sampai 5,98 |
| Teks mode terang (utama / redup) | 17,85 / 6,01 |
| Warna grafik (non-teks) gelap / terang | terendah 3,85 / 3,19 |

**Batasan jujur:**
- Tombol **Masuk** pada login (Flutter dan web) memakai gradien violet → indigo → cyan terang. Rasio terendah di area teks **3,68**, di bawah 4,5 untuk teks 15 px tebal. Dipertahankan karena tampilan login sudah disetujui; perbaikannya (menggelapkan ujung cyan) belum dilakukan dan belum dihitung ulang.
- Pengukuran **DOM yang dirender** (seperti pada Opsi C) belum diulang untuk tema Crystal; yang diukur di atas adalah pasangan token.

### 8.5 Dashboard (susunan padat)

Urutan: banner ramping, 6 kartu angka, panel filter, baris A (3 grafik), baris B (2 tabel + 1 daftar), baris C (kompetensi + ringkasan), lalu bagian lama (jurusan, status alumni, kampus, industri) dan pintasan.

| Widget | Sumber data (`GET /api/admin/stats`) | Mengikuti filter |
|---|---|---|
| 6 kartu angka | `total_siswa`, `total_alumni`, `total_guru`, `prestasi_approved`, `prestasi_pending`, `tracer_filled` | tidak (angka global) |
| Donat status validasi | `prestasi_status` | ya |
| Tren prestasi per tahun | `prestasi_per_tahun` (diajukan dan disetujui) | tingkat dan jurusan; **tidak** tahun |
| Prestasi per tingkat | `prestasi_per_tingkat` (tervalidasi) | ya |
| Top 10 siswa berprestasi | `top_siswa` | ya |
| Rekap per jurusan | `rekap_jurusan` | tidak |
| Prestasi terbaru | `prestasi_terbaru` | ya |
| Kompetensi per tahun pelajaran, level | `kompetensi_per_tahun`, `kompetensi_per_level` | tidak |
| Ringkasan teks | dihitung di browser dari data di atas | ya |
| Panel filter | `filter_options` (tahun, tingkat, jurusan) | |

- **Filter** lewat query `?tahun=&tingkat=&jurusan=`. Semua nilai dipasang sebagai parameter terikat; percobaan nilai berbahaya (injeksi SQL, array, angka sangat besar) tidak menyebabkan error maupun merusak data.
- **Tren per tahun, bukan per bulan:** seluruh 46 prestasi di database dibuat pada bulan yang sama (Oktober 2026), sehingga grafik per bulan hanya akan satu titik. Kolom `tahun` tersebar 2024 sampai 2026, jadi itu yang dipakai.
- **Ekspor CSV** membuat berkas di browser dari data yang sedang tampil (termasuk filter aktif); tidak ada endpoint baru.
- **Guru** dapat membuka dashboard; tautan ke halaman Siswa & Alumni (khusus Admin) disembunyikan baginya.

### 8.6 Tujuh halaman lain
- **Kartu angka** (Siswa & Alumni, Tracer, Arsip): dari satu blok bergaris menjadi kartu terpisah dengan garis gradien di atasnya.
- **Toolbar** (pencarian dan filter) menjadi panel; tab filter aktif (Validasi Prestasi) bergradien.
- **Tabel:** judul huruf kapital, baris menyala lembut saat disentuh, avatar lima warna bergilir (varian gelap dan terang), badge berbentuk pil.
- **Modal:** sudut 22 px, latar belakang buram, kontrol lebih membulat. **Keadaan kosong/galat:** ikon dalam kotak berwarna.
- **Tracer:** donat dengan total di tengah dan batang gradien (memakai `ChartTheme.crystal`).

### 8.7 Login Web dan aplikasi mobile
- **Beranda (`index.html`, sejak 27 Nov 2026):** landing page profil sekolah (hero dua lapis + karakter ilustrasi, Jurusan pinned, Prestasi horizontal, galeri + lightbox; `css/landing.css`, `js/landing.js`, GSAP lokal di `js/vendor/`).
- **Login Web (`login.html`, dulu `index.html`):** latar foto kampus + kristal beranimasi, partikel neon, **kartu putih melayang** (kiri di layar lebar, bawah di layar sempit), pilihan peran Administrator/Guru/Manual dengan indikator geser, getar saat gagal, centang hijau dan kilau saat berhasil. Gambar HP dipakai di layar sempit, gambar desktop di layar lebar. Menghormati `prefers-reduced-motion`.
- **Aplikasi Flutter:** `lib/pages/splash_page_v2.dart`, `lib/pages/login_page_v2.dart`, `lib/widgets/neon_kit.dart` (palet, pemilih gambar HP/laptop, partikel). Dipasang lewat saklar `kUseNewAuthUi` di `lib/routes/app_pages.dart` (`false` = kembali ke splash dan login lama). Gambar `assets/images/bg_hp.jpg` dan `bg_desktop.jpg`.
- Ikon status bar di aplikasi dibuat **gelap** karena latar siang hari.

### 8.8 Hasil pengujian (16 November 2026)

| Bagian | Hasil |
|---|---|
| Tes backend (`php artisan test`, SQLite memori) | 20 lulus, 412 pernyataan |
| `flutter analyze` seluruh proyek | tidak ada masalah |
| Tes widget Flutter | lulus (diperbarui: sebelumnya usang sejak commit awal) |
| API: login 4 peran, hak akses tiap endpoint, tanpa/palsu token, validasi, filter berbahaya, konsistensi angka, logout | 78 dari 78 lulus |
| Web Admin: 8 halaman x 3 lebar (390/820/1440 px) | termuat, tanpa error konsol, tanpa elemen melebar |
| Web Admin: peran Admin, Guru (menu terbatas, URL khusus Admin diarahkan ke dashboard), Siswa (ditolak) | sesuai |
| Web Admin: pencarian, tab status prestasi, tema bertahan setelah muat ulang, drawer HP, token palsu/tanpa token, logout | sesuai |
| Aplikasi di HP (build debug dan release): salah sandi, login Siswa dan Alumni, tampilan per peran, keluar, sesi bertahan saat dibuka ulang, log tanpa galat | sesuai |
| APK release | 61,2 MB (batas proyek 120 MB) |

### 8.9 Keterbatasan
- **Belum diuji:** aksi yang menulis data (simpan pengguna baru, Import CSV, promosi alumni, setujui/tolak prestasi, unggah arsip, isi tracer, ubah password), notifikasi push (Firebase belum dikonfigurasi), Android 8, browser selain Chrome, dan beban banyak pengguna.
- Widget pengalih tema di aplikasi (`theme_segmented_switch.dart`) melaporkan overflow sekitar 3 piksel pada font bawaan lingkungan tes; di HP pas, tetapi bisa overflow bila font sistem diperbesar.
- Tangkapan layar di README dan laporan masih dari tampilan sebelum Crystal Soft.
- Tombol Masuk login: lihat batasan kontras pada 8.4.
