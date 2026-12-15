<div align="center">

  <img src="./assets/images/logo_salut.png" alt="Logo SALUT" width="160" />

# 🎓 SALUT (Sistem Arsip Kelulusan & Tracer Study Terpadu)

### _Integrated Academic Graduation Archive, SKPI Portfolio & Alumni Tracer Study System_

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Laravel](https://img.shields.io/badge/Laravel-12.x-FF2D20?logo=laravel&logoColor=white)](https://laravel.com)
[![PHP](https://img.shields.io/badge/PHP-8.2%2B-777BB4?logo=php&logoColor=white)](https://php.net)
[![MySQL](https://img.shields.io/badge/MySQL-8.0%2B-4479A1?logo=mysql&logoColor=white)](https://mysql.com)
[![Firebase](https://img.shields.io/badge/Firebase-FCM%20Push-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![JWT](https://img.shields.io/badge/Auth-JWT%20Keystore-000000?logo=jsonwebtokens&logoColor=white)](https://jwt.io)
[![License](https://img.shields.io/badge/License-Academic%20Project-success)](#)

  <p align="center">
    <b>Aplikasi Ekosistem Terpadu Berbasis Mobile (Flutter) dan Web Administrator (Laravel API & Modern Web)</b><br>
    Dirancang khusus untuk Tata Kelola Arsip Kelulusan, Portofolio SKPI Siswa, dan Pelacakan Jenjang Karir Alumni SMK.
  </p>

  <p align="center">
    <b>Penyusun:</b> Wemvi Afrialdo &bull; <b>NPM:</b> 2413025052<br>
    <b>Program Studi:</b> Pendidikan Teknologi Informasi &bull; <b>Fakultas:</b> FKIP Universitas Lampung<br>
    <b>Studi Kasus Implementasi:</b> SMK Negeri 1 Liwa
  </p>

</div>

---

## 📑 Daftar Isi

1. [Latar Belakang & Gambaran Umum Proyek](#-1-latar-belakang--gambaran-umum-proyek)
2. [Arsitektur Ekosistem Sistem](#-2-arsitektur-ekosistem-sistem)
3. [Matriks Peran & Hak Akses Pengguna](#-3-matriks-peran--hak-akses-pengguna)
4. [Fitur Unggulan](#-4-fitur-unggulan)
5. [Struktur Direktori Repositori](#-5-struktur-direktori-repositori)
6. [Akun Pengujian](#-6-akun-pengujian)
7. [Dokumentasi Ringkas Endpoint REST API](#-7-dokumentasi-ringkas-endpoint-rest-api)
8. [Milestone & Riwayat Pembaruan](#-8-milestone--riwayat-pembaruan)

---

## 🌟 1. Latar Belakang & Gambaran Umum Proyek

Pengelolaan administrasi kelulusan pada institusi pendidikan kejuruan (SMK) sering kali menghadapi berbagai kendala operasional, seperti:

- **Penyimpanan Berkas Konvensional**: Arsip fisik dokumen ijazah, SKL, dan sertifikasi rentan rusak atau hilang.
- **Kesulitan Pendataan Jejak Karir (Tracer Study)**: Sulitnya memantau apakah alumni telah bekerja di industri mitra (_DUDI_), melanjutkan ke perguruan tinggi, atau berwirausaha.
- **Portofolio Kejuruan yang Terfragmentasi**: Siswa SMK memiliki banyak keahlian teknis dan sertifikat uji kompetensi yang belum terakomodasi secara resmi dalam format **SKPI (Surat Keterangan Pendamping Ijazah)**.

**SALUT (Sistem Arsip Kelulusan & Tracer Study Terpadu)** hadir sebagai solusi komprehensif berbasis teknologi digital mutakhir. Sistem ini menghubungkan sekolah, siswa aktif, dan alumni dalam satu ekosistem _omnichannel_ yang aman, cepat, dan transparan.

---

## 🏛️ 2. Arsitektur Ekosistem Sistem

Ekosistem SALUT dibangun dengan pola pemisahan modular (_Separation of Concerns_) berstandar industri:

```mermaid
graph TD
    subgraph Mobile Client ["📱 Mobile Client (Flutter Cross-Platform)"]
        UI_Siswa["Dashboard Siswa Aktif"]
        UI_Alumni["Dashboard Alumni"]
        SKPI_Client["Pengajuan SKPI & Portofolio"]
        Tracer_Client["Kuesioner Tracer Study"]
        FCM_Client["Firebase Push Notification"]
    end

    subgraph Web Client ["💻 Website (Crystal Soft)"]
        Landing_Page["Beranda Profil Sekolah (publik)"]
        Admin_Panel["Dashboard Analitik Kejuruan"]
        Arsip_Panel["Manajemen Berkas & Ijazah"]
        Validasi_Panel["Verifikasi Keahlian SKPI"]
        Jadwal_Panel["Penjadwalan Kelulusan Otomatis"]
    end

    subgraph Backend Engine ["⚙️ Backend Engine (Laravel 12 REST API)"]
        Auth_JWT["JWT Authenticator & Middleware"]
        API_Routes["REST API Endpoints"]
        Cron_Scheduler["Artisan Scheduler & Task Runner"]
    end

    subgraph Storage ["💾 Data Layer (MySQL Database)"]
        DB_Users[("Tabel Users & Roles")]
        DB_Skills[("Tabel Student Skills & SKPI")]
        DB_Arsip[("Tabel Archive Documents")]
        DB_Tracer[("Tabel Tracer Study")]
        DB_Schedules[("Tabel Graduation Schedules")]
    end

    Mobile Client <-->|HTTPS / REST API / Bearer JWT| Backend Engine
    Web Client <-->|HTTPS / REST API / Bearer JWT| Backend Engine
    Backend Engine <-->|Eloquent ORM & PDO| Storage
```

---

## 👥 3. Matriks Peran & Hak Akses Pengguna

| Peran (_Role_)                |  Platform  | Fitur Utama & Batas Wewenang                                                                                                                                      |
| :---------------------------- | :--------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Administrator Sekolah**     |  Website   | Kelola akun (tambah, impor CSV, promosi ke alumni), unggah arsip ijazah/SKL, jadwal kelulusan otomatis, dashboard analitik, ekspor CSV tracer study dan **data alumni per tahun lulus** (bahan akreditasi). |
| **Guru**                      |  Website   | Validasi prestasi siswa, input nilai rapor dan kompetensi (SKPI), melihat dashboard dan rekap tracer. Tidak bisa melihat akun admin, mengunggah arsip, atau mengekspor data. |
| **Siswa Aktif (Kelas X-XII)** | Aplikasi Android | Melihat rapor dan portofolio kompetensi sendiri, mengunggah prestasi beserta sertifikat, mengganti kata sandi. |
| **Alumni**                    | Aplikasi Android | Mengunduh arsip ijazah/SKL miliknya, mengisi tracer study (**hanya alumni**), melihat portofolio. |

Aplikasi Android menolak login akun guru/admin, dan setiap endpoint memeriksa peran di server (diuji oleh `tests/Feature/HakAksesPeranTest.php`).

---

## ✨ 4. Fitur Unggulan

- **Backend REST API (Laravel 12):** autentikasi JWT, middleware peran, dan endpoint terproteksi untuk seluruh data.
- **Aplikasi Mobile (Flutter):** tema Crystal Neon, tampilan dan menu berubah otomatis sesuai peran (Siswa Aktif atau Alumni) setelah login.
- **Portofolio SKPI:** siswa mengunggah sertifikat kompetensi, guru memvalidasi (`pending`, `approved`, `rejected`).
- **Arsip Digital:** ijazah, SKL, dan dokumen kelulusan disimpan privat per angkatan dan NISN, hanya bisa diunduh pemiliknya.
- **Otomatisasi Kelulusan:** perintah terjadwal `salut:promote-alumni` mengubah siswa menjadi alumni saat jadwal pengumuman tiba, disertai notifikasi.
- **Tracer Study:** kuesioner dinamis untuk alumni (Bekerja, Kuliah, Wirausaha, Mencari Kerja).
- **Web Admin:** dashboard analitik Chart.js, manajemen akun, arsip, prestasi, rapor, dan ekspor data alumni.

**Keadaan terkini (27 November 2026).**

- **Beranda publik** (`salut_web_admin/index.html`): profil SMK Negeri 1 Liwa dengan hero dua lapis (foto sekolah + ilustrasi siswa), visi-misi dan prestasi dari situs resmi sekolah, jurusan, karya siswa, ekstrakurikuler, serta kontak dan peta. Tombol **Masuk** membuka `login.html`.
- **Panel admin/guru**: login dan 8 halaman bertema **Crystal Soft** (gelap bawaan, tema terang lewat tombol di pojok kanan atas). Rincian desain ada di [`salut_web_admin/DESIGN.md`](./salut_web_admin/DESIGN.md).

---

## 📂 5. Struktur Direktori Repositori

```text
apps_sekolah/
│
├── assets/                         # Aset visual & logo aplikasi mobile
│   ├── images/logo_salut.png       # Logo resmi transparan SALUT
│   ├── images/bg_hp.jpg            # Latar splash/login HP (±340 KB, salinan teroptimalkan)
│   ├── images/bg_desktop.jpg       # Latar layar lebar (±350 KB)
│   └── ...
├── lib/                            # Kode Sumber Utama Mobile Flutter
│   ├── models/                     # Model data (User, Skill, Rapor, dll.)
│   ├── widgets/neon_kit.dart       # Palet Crystal Neon, pemilih gambar HP/laptop, partikel
│   ├── pages/                      # Antarmuka Layar (Splash, Login, Dashboard, dll.)
│   │   ├── splash_page_v2.dart     # Splash baru (garis pindai hologram)
│   │   └── login_page_v2.dart      # Login baru (kartu putih melayang)
│   ├── routes/                     # Definisi rute navigasi GetX / AppPages
│   ├── services/                   # Service API (Dio HTTP client, FCM Service)
│   └── main.dart                   # Titik awal masuk (Entry Point) Flutter
│
├── salut_backend/                  # [SERVER BACKEND RESTful API]
│   ├── app/Http/Controllers/Api/   # Controller API (Auth, Admin, Skill, Tracer)
│   ├── app/Console/Commands/       # Cron Job Artisan (PromoteAlumni)
│   ├── database/migrations/        # Skrip migrasi skema tabel MySQL
│   ├── routes/api.php              # Pemetaan seluruh REST API Endpoints
│   ├── config/cors.php             # Daftar origin yang diizinkan
│   ├── tests/Feature/              # Tes backend (hak akses 4 peran, logout, dokumen rahasia, FCM)
│   ├── storage/app/private/        # Dokumen rahasia: angkatan_{tahun}/nisn_{nisn}/...
│   └── .env.example                # Templat konfigurasi tanpa secret
│
├── salut_web_admin/                # [WEBSITE: BERANDA PUBLIK + PANEL ADMIN & GURU]
│   ├── index.html                  # Beranda / landing page profil sekolah
│   ├── login.html                  # Login admin & guru
│   ├── dashboard.html              # Dashboard analitik
│   ├── students.html               # Akun siswa/alumni/guru, impor CSV, data alumni per tahun lulus
│   ├── arsip.html                  # Arsip ijazah/SKL alumni
│   ├── prestasi.html, rapor.html, skills.html, tracer.html, schedules.html
│   ├── css/app.css, css/crystal.css # Token dasar + tema Crystal Soft (panel)
│   ├── css/style.css               # Gaya halaman login
│   ├── css/landing.css, js/landing.js # Tata letak & interaksi beranda (galeri, lightbox, efek scroll)
│   ├── js/vendor/gsap-3.12.5/      # GSAP + ScrollTrigger lokal (tanpa CDN) beserta lisensi
│   ├── js/api.js, js/auth.js       # Klien API (token diperpanjang otomatis) & sesi/tema
│   ├── js/config.js                # Alamat backend (API_BASE)
│   ├── img/landing/                # Foto beranda; kredit foto ilustrasi di SUMBER-FOTO.txt
│   └── DESIGN.md                   # Keputusan desain dan hasil uji
│
├── test/widget_test.dart           # Tes widget Flutter (splash lalu login)
├── start_salut.bat                 # Menjalankan backend & penjadwal, lalu membuka beranda
├── DATA_LOGIN_SALUT.example.txt    # Contoh data login, password disamarkan
├── _privat/                        # Data login asli, lokal saja, tidak masuk git
└── README.md                       # Dokumentasi Repositori ini
```

---

## 🔑 6. Akun Pengujian

Akun berikut dibuat oleh `salut_backend/database/seeders/UserSeeder.php` dan dipakai untuk login dengan **NISN**:

| Peran  | NISN         | Platform         |
| :----- | :----------- | :--------------- |
| Admin  | `0000000001` | Web Admin        |
| Guru   | `0000000002` | Web Admin        |
| Siswa  | `0054321987` | Aplikasi Android |
| Alumni | `0067890123` | Aplikasi Android |

Password ada di seeder dan di `_privat/` pada komputer lokal. Format contohnya ada di `DATA_LOGIN_SALUT.example.txt`. Akun ini hanya untuk pengembangan.

> ⚠️ Kata sandi akun uji pernah tertanam di kode login (web dan Android) yang sudah di-push. Ganti kata sandinya, dan jangan pakai akun uji di server sungguhan. Login dibatasi 5 kali salah per menit.

---

## 🌐 7. Dokumentasi Ringkas Endpoint REST API

Semua endpoint wajib header `Authorization: Bearer <token>`, kecuali `POST /api/login`. `POST /api/refresh` menerima token yang baru kedaluwarsa dan mengembalikan token baru (web dan Android melakukannya otomatis). Akun nonaktif selalu ditolak. Daftar lengkap: `php artisan route:list --path=api`.

| Method         | Endpoint                                   | Akses              | Fungsi                                      |
| :------------- | :----------------------------------------- | :----------------- | :------------------------------------------ |
| `POST`         | `/api/login`                               | Publik (maks. 5 salah/menit) | Login dengan NISN dan password    |
| `POST`         | `/api/refresh`                             | Token (boleh kedaluwarsa) | Memperpanjang sesi                   |
| `POST`         | `/api/logout`                              | Login              | Mengakhiri sesi                             |
| `GET`, `PATCH` | `/api/profile`, `/api/profile/password`, `/api/profile/fcm-token` | Login | Profil, ganti sandi, token notifikasi |
| `GET`, `POST`  | `/api/prestasi`                            | Login              | Daftar dan unggah prestasi sendiri          |
| `GET`          | `/api/prestasi/{id}/sertifikat`            | Pemilik/Guru/Admin | Mengunduh sertifikat                        |
| `GET`          | `/api/arsip`, `/api/arsip/{id}/download`   | Pemilik (atau Admin untuk unduh) | Arsip dokumen sendiri         |
| `POST`         | `/api/arsip`                               | Admin              | Mengunggah arsip siswa                      |
| `GET`          | `/api/tracer-study`                        | Login              | Melihat isian tracer sendiri                |
| `POST`         | `/api/tracer-study`                        | Alumni             | Mengisi tracer study                        |
| `GET`          | `/api/rapor/my`, `/api/skills/my`          | Login              | Nilai rapor dan portofolio sendiri          |
| `GET`          | `/api/admin/stats`, `/api/admin/skills/stats` | Admin/Guru      | Statistik dashboard                         |
| `GET`, `POST`  | `/api/admin/users`, `/api/admin/users/import-csv` | Admin (`GET` juga Guru, tanpa akun admin) | Daftar, tambah, dan impor pengguna |
| `PATCH`        | `/api/admin/users/{id}/promote`            | Admin              | Promosi siswa menjadi alumni                |
| `GET`          | `/api/admin/alumni/export?tahun=`, `/api/admin/alumni/rekap-export`, `/api/admin/alumni/tahun-lulus` | Admin | Data alumni per tahun lulus & rekap akreditasi (CSV) |
| `GET`, `PATCH` | `/api/admin/achievements`, `.../{id}/validate` | Admin/Guru     | Validasi prestasi                           |
| `GET`          | `/api/admin/tracer-studies`, `.../export-csv` | Admin/Guru (CSV hanya Admin) | Rekap tracer study          |
| `GET`, `POST`  | `/api/admin/schedules`                     | Admin              | Jadwal kelulusan                            |
| `GET`          | `/api/admin/arsip-alumni`, `/api/admin/arsip/{id}` | Admin      | Kelengkapan arsip alumni                    |
| `GET`, `POST`  | `/api/guru/rapor/students`, `.../{id}`     | Guru/Admin         | Melihat dan mengisi rapor (hanya akun siswa) |
| `GET`, `POST`, `DELETE` | `/api/guru/skills/...`            | Guru/Admin         | Kompetensi siswa (hanya akun siswa/alumni)  |

### Penyimpanan Dokumen

Dokumen disimpan di disk privat (`storage/app/private`) dengan struktur `angkatan_{tahun}/nisn_{nisn}/...` dan hanya bisa diunduh lewat endpoint berproteksi JWT. Folder `public/storage` tidak boleh berisi dokumen rahasia.

---

## 📈 8. Milestone & Riwayat Pembaruan

- **Milestone 1**: Instalasi environment, perancangan basis data relasional 8 tabel, dan arsitektur repositori.
- **Milestone 2**: Pembangunan backend API Laravel, otentikasi JWT, proteksi CORS, dan model data Eloquent.
- **Milestone 3**: Pengembangan antarmuka mobile Flutter, Dio Client, Keystore Token Storage, dan Dynamic Role Logic.
- **Milestone 4**: Modul SKPI (Surat Keterangan Pendamping Ijazah), upload portofolio, dan pengarsipan digital.
- **Milestone 5**: Penjadwalan otomatis kelulusan (_Cron Scheduler_), integrasi Firebase Cloud Messaging (FCM), kuesioner Tracer Study, dan proteksi ganti sandi.
- **Milestone 6**: Redesign total antarmuka web dan mobile analitik grafik Chart.js offline, dan integrasi logo resmi resolusi tinggi.

### Pembaruan 5 November 2026: Keamanan dan Perapian

- **Dokumen:** unggahan baru memakai `angkatan_{tahun}/nisn_{nisn}/...`, nama file dari klien tidak lagi dipakai untuk sertifikat, dan rute `/storage` milik disk privat dimatikan.
- **Web admin:** alamat backend dipusatkan di `js/config.js`.
- **Konfigurasi:** `.env.example` dilengkapi tanpa secret, dan `config/cors.php` dibuat tanpa wildcard.

### Pembaruan 16 November 2026: Tema Crystal dan Pengujian Menyeluruh

- **Milestone 7:** tema **Crystal Neon** (splash dan login mobile, login web) dan **Crystal Soft** (dashboard dan 7 halaman Web Admin), dengan latar foto kampus dan kristal SALUT, tema gelap bawaan dan tema terang pilihan.
- **Dashboard baru:** 6 kartu angka, filter tahun/tingkat/jurusan, ekspor CSV, dan widget prestasi/kompetensi. Backend `GET /api/admin/stats` mendapat data baru (hanya data baca; tabel tidak berubah).
- **Perbaikan:** pesan "NISN atau password salah" di login web sempat hilang (401 dianggap sesi habis); tautan Siswa & Alumni disembunyikan dari Guru; pemanggilan `/logout` berulang saat token tidak valid dihentikan; tes widget Flutter yang usang diperbarui.
- **Pengujian:** 20 tes backend lulus, `flutter analyze` bersih, tes widget lulus, 78 pemeriksaan API (hak akses tiap peran, validasi, filter berbahaya) lulus, Web Admin diuji di 3 lebar layar dan 3 peran, aplikasi diuji langsung di HP (debug dan release). Rincian dan keterbatasan ada di `salut_web_admin/DESIGN.md` bagian 8.
- **Build release:** `app-release.apk` ±61 MB dipasang ke HP uji.
- **Dokumen:** `DESIGN.md` diperbarui; README di root diselaraskan (akun, endpoint, perintah migrasi).
- **Kredensial:** data login asli dipindah ke `_privat/`, dengan contoh di `DATA_LOGIN_SALUT.example.txt`.
- **FCM:** galat inisialisasi kini tertangkap dan dicatat. Backend kini punya pengirim notifikasi kelulusan, dan token perangkat tersimpan di server.
- **Hak akses:** unggah arsip kini hanya untuk Admin.
- **Skrip dan tes:** menambah `start_salut.bat` dan `tests/Feature/DokumenRahasiaTest.php`.
- **Dokumentasi:** README diselaraskan dengan kode: versi Laravel, cara login, daftar endpoint, dan status FCM.

**Data lama:** 180 dokumen dan 1 sertifikat dipindah ke struktur `angkatan_{tahun}/nisn_{nisn}/...`. Lima file sertifikat di `achievements/6/` tetap di tempatnya karena tidak tercatat di database.

**Kunci dan riwayat git:** `APP_KEY` dan `JWT_SECRET` diganti karena pernah bocor, dan riwayat git dibersihkan. Hash commit lama berubah, sehingga salinan repo lain perlu di-clone ulang.

### Pembaruan 27 November 2026: Beranda, Keamanan, dan Data Alumni

- **Beranda publik** jadi halaman pertama website; login pindah ke `login.html`. Nama sekolah di seluruh proyek dan database menjadi **SMK Negeri 1 Liwa**.
- **Keamanan:** batas percobaan login, sesi diperpanjang otomatis (web & Android), akun nonaktif langsung ditolak (middleware proyek kini benar-benar terpasang), tracer hanya alumni, impor CSV divalidasi per baris, ekspor CSV aman dari rumus Excel, kredensial tertanam di login web & Android dihapus, Android menolak akun guru/admin.
- **Data alumni per tahun lulus** (Admin → Siswa & Alumni): unduh data alumni per tahun dan rekap untuk akreditasi.
- **Pengujian:** 33 tes backend lulus (termasuk 22 endpoint × 4 peran), `flutter analyze` bersih, tes widget lulus.

---

<div align="center">
  <sub>Dikembangkan dengan penuh dedikasi oleh <b>Wemvi Afrialdo (NPM 2413025052)</b> &bull; Program Studi Pendidikan Teknologi Informasi, Universitas Lampung &bull; 2026</sub>
</div>
