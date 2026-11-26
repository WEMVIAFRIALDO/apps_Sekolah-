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

## 📄 Berkas Dokumen Laporan Resmi Proyek

Seluruh naskah laporan akademik, dokumentasi instalasi, pengujian API, dan integrasi mobile tersimpan dalam format dokumen **Microsoft Word (`.docx`)** dan **Web Preview (`.html`)**:

| Nama Dokumen Laporan                               | Format  | Deskripsi Isi Dokumen                                                                                                                                                                                          |                           Tautan Langsung                            |
| :------------------------------------------------- | :-----: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------: |
| **Laporan Lengkap Master (Bab 1 - 6 + Instalasi)** | `.docx` | Dokumen akademik komprehensif 35-40 halaman, mencakup Laporan 1 & 2 (Instalasi), Laporan 3 (Backend API), Laporan 4 (Frontend Mobile), Laporan 5 (SKPI & Portofolio), dan Laporan 6 (Automasi & Tracer Study). | [📂 Buka Dokumen](./Laporan_Lengkap_Sistem_SALUT_dan_Instalasi_Terbaru.docx) |
| **Pratinjau Laporan Web Interaktif**               | `.html` | Versi web yang dapat langsung dibuka dan dibaca di Google Chrome / browser tanpa perlu Microsoft Word.                                                                                                         |         [🌐 Buka di Browser](./Laporan_Lengkap_3_4_5_6.html)         |

---

## 📑 Daftar Isi

1. [Berkas Dokumen Laporan Resmi Proyek](#-berkas-dokumen-laporan-resmi-proyek)
2. [Latar Belakang & Gambaran Umum Proyek](#-1-latar-belakang--gambaran-umum-proyek)
3. [Arsitektur Ekosistem Sistem](#-2-arsitektur-ekosistem-sistem)
4. [Matriks Peran & Hak Akses Pengguna](#-3-matriks-peran--hak-akses-pengguna)
5. [Fitur Unggulan & Galeri Screenshot Implementasi](#-4-fitur-unggulan--galeri-screenshot-implementasi)
   - [A. Backend RESTful API & Basis Data (Laporan 3)](#a-backend-restful-api--basis-data-laporan-3)
   - [B. Frontend Mobile & Dynamic Role Logic (Laporan 4)](#b-frontend-mobile--dynamic-role-logic-laporan-4)
   - [C. Portofolio SKPI & Pengarsipan Dokumen Digital (Laporan 5)](#c-portofolio-skpi--pengarsipan-dokumen-digital-laporan-5)
   - [D. Otomatisasi Kelulusan, Push Notification FCM & Tracer Study (Laporan 6)](#d-otomatisasi-kelulusan-push-notification-fcm--tracer-study-laporan-6)
   - [E. Dashboard Web Admin & Analitik Kejuruan SMK](#e-dashboard-web-admin--analitik-kejuruan-smk)
6. [Struktur Direktori Repositori](#-5-struktur-direktori-repositori)
7. [Panduan Instalasi & Menjalankan Sistem](#-6-panduan-instalasi--menjalankan-sistem)
8. [Akun Pengujian](#-7-akun-pengujian)
9. [Dokumentasi Ringkas Endpoint REST API](#-8-dokumentasi-ringkas-endpoint-rest-api)
10. [Setup Push Notification (FCM)](#-9-setup-push-notification-fcm)
11. [Panduan Produksi](#-10-panduan-produksi)
12. [Milestone & Riwayat Pembaruan](#-11-milestone--riwayat-pembaruan)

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

## 📸 4. Fitur Unggulan & Galeri Screenshot Implementasi

Dokumentasi ini diselaraskan secara detail dengan seluruh rangkaian pengujian dan laporan kemajuan sistem (Laporan 1 s.d. 6):

### A. Backend RESTful API & Basis Data (Laporan 3)

Backend SALUT dibangun di atas **Laravel 12** dengan arsitektur REST API murni, menggunakan protokol autentikasi aman berbasis JWT (_JSON Web Tokens_).

|                                Parameter Konfigurasi `.env`                                |                                       Migrasi & Model Eloquent                                        |
| :----------------------------------------------------------------------------------------: | :---------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan3_01_env.png" width="400" alt="Konfigurasi .env" /> | <img src="./laporan_screenshots/laporan3_02_migration_model.png" width="400" alt="Model & Migrasi" /> |
|             _Konfigurasi database MySQL, JWT Secret Key, dan port server API._             |                  _Relasi data relasional antar entitas user, siswa, dan kelulusan._                   |

|                               Struktur Relasional phpMyAdmin                                |                           Routing Endpoint API (`routes/api.php`)                            |
| :-----------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan3_03_phpmyadmin.png" width="400" alt="phpMyAdmin" /> | <img src="./laporan_screenshots/laporan3_04_routes_api.png" width="400" alt="Routing API" /> |
|              _Visualisasi tabel users, graduation_schedules, dan token auth._               |           _Definisi rute public, auth, serta route group berproteksi middleware._            |

|                           Hasil Pengujian Endpoint API Login (200 OK)                           |                                    Manajemen Versi Git & GitHub                                     |
| :---------------------------------------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan3_05_api_testing.png" width="400" alt="Pengujian API" /> | <img src="./laporan_screenshots/laporan3_07_github_backend.png" width="400" alt="GitHub Backend" /> |
|                  _Respons JSON valid dengan JWT Bearer Token dan detail user._                  |                    _Repositori kode backend terkelola rapi pada remote GitHub._                     |

---

### B. Frontend Mobile & Dynamic Role Logic (Laporan 4)

Antarmuka mobile dikembangkan menggunakan **Flutter 3.x** dengan tema **Crystal Neon** (diperbarui 16 November 2026): latar foto kampus siang hari berisi kristal SALUT, kartu login putih yang melayang, splash dengan garis pindai hologram, dan ledakan kilau saat login berhasil, seluruhnya memakai animasi bawaan Flutter tanpa package tambahan. Tampilan splash dan login lama tetap tersedia lewat saklar `kUseNewAuthUi` di `lib/routes/app_pages.dart`. Aplikasi menerapkan _Role-Based Access Control_ (RBAC) dinamis saat sesi login terbentuk.

|                                        Kode Halaman Login Mobile                                         |                               Integrasi Dio HTTP Client & JWT Interceptor                               |
| :------------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan4_01_login_page_code.png" width="400" alt="Kode Login Flutter" /> | <img src="./laporan_screenshots/laporan4_02_api_service_code.png" width="400" alt="Dio HTTP Service" /> |
|                      _Penerapan form validasi reactive dan transisi visual modern._                      |             _Injeksi otomatis header `Authorization: Bearer <token>` pada setiap request._              |

|                                      Antarmuka Login Mobile Terenkripsi                                      |                                  Logika Pembeda Role Siswa vs Alumni                                  |
| :----------------------------------------------------------------------------------------------------------: | :---------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan4_03_login_mobile_app.png" width="400" alt="Tampilan Login Mobile" /> | <img src="./laporan_screenshots/laporan4_06_role_logic_code.png" width="400" alt="Role Logic Code" /> |
|                        _Tampilan logo transparan dengan input NISN/Email dan sandi._                         |                _Kondisional rendering menu berdasarkan nilai kolom `role` pada token._                |

|                                       Dashboard Siswa Aktif (Kelas X-XII)                                       |                                     Dashboard Alumni (Kelulusan Terbit)                                     |
| :-------------------------------------------------------------------------------------------------------------: | :---------------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan4_04_dashboard_siswa_app.png" width="400" alt="Dashboard Siswa Aktif" /> | <img src="./laporan_screenshots/laporan4_05_dashboard_alumni_app.png" width="400" alt="Dashboard Alumni" /> |
|                        _Fokus pada pengajuan SKPI, jadwal ujian, dan status kelulusan._                         |                  _Fokus pada pengambilan arsip ijazah digital dan kuesioner tracer study._                  |

---

### C. Portofolio SKPI & Pengarsipan Dokumen Digital (Laporan 5)

Mengakomodasi kebutuhan verifikasi kompetensi kejuruan siswa SMK sesuai standar BNSP dan Kemendikbudristek:

|                               Migrasi Tabel SKPI (`student_skills`)                               |                                     Validasi Controller Portofolio                                      |
| :-----------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan5_01_migration_skpi.png" width="400" alt="Migrasi SKPI" /> | <img src="./laporan_screenshots/laporan5_03_skill_controller.png" width="400" alt="Skill Controller" /> |
|     _Struktur field: nama keahlian, nomor sertifikat, instrumen penerbit, dan bukti berkas._      |        _Metode CRUD portofolio beserta validasi status `pending`, `approved`, atau `rejected`._         |

|                                    Pengujian API Portofolio & SKPI                                     |                                     Tampilan Mobile Manajemen SKPI Siswa                                     |
| :----------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan5_04_api_skills_test.png" width="400" alt="Testing API SKPI" /> | <img src="./laporan_screenshots/laporan5_06_skills_mobile_app.png" width="400" alt="Aplikasi Mobile SKPI" /> |
|                 _Verifikasi respons endpoint pengajuan dan filtering data portofolio._                 |                  _Antarmuka siswa untuk mengunggah sertifikat uji kejuruan secara mandiri._                  |

|                                  Pengarsipan Digital Ijazah & SKL                                   |                                    Sinkronisasi Repositori Git                                    |
| :-------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan5_07_arsip_mobile_app.png" width="400" alt="Arsip Mobile" /> | <img src="./laporan_screenshots/laporan5_08_git_push.png" width="400" alt="Git Push Laporan 5" /> |
|         _Pusat pengunduhan berkas legalisir digital (Ijazah, SKHUN, dan Transkrip Nilai)._          |                 _Pencatatan riwayat commit dan push fitur pengarsipan ke GitHub._                 |

---

### D. Otomatisasi Kelulusan, Push Notification FCM & Tracer Study (Laporan 6)

Fitur automasi enterprise untuk meniadakan proses manual administrasi tahunan:

> **Status FCM:** kode penerima di Flutter dan pengirim di backend sudah ada, tetapi belum aktif karena butuh kredensial Firebase. Lihat [Setup Push Notification](#-9-setup-push-notification-fcm).

|                                     Implementasi FCM Service Client                                     |                                      Tampilan Notifikasi Broadcast Kelulusan                                       |
| :-----------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan6_01_fcm_service_code.png" width="400" alt="Kode FCM Service" /> | <img src="./laporan_screenshots/laporan6_02_fcm_notification_app.png" width="400" alt="Tampilan Notifikasi FCM" /> |
|               _Penanganan token registrasi FCM di Android Keystore dan message listener._               |                   _Push notifikasi resmi pengumuman kelulusan langsung ke bilah notifikasi HP._                    |

|                              Engine Otomatisasi Kelulusan (Artisan Command)                               |                                           Eksekusi Penjadwalan di Terminal                                           |
| :-------------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan6_03_cron_promote_code.png" width="400" alt="Kode Cron Promote" /> | <img src="./laporan_screenshots/laporan6_04_cron_execution_terminal.png" width="400" alt="Eksekusi Terminal Cron" /> |
|    _Logika otomatis pengubahan status siswa kelas XII menjadi alumni tepat saat waktu kelulusan tiba._    |                    _Hasil log eksekusi `php artisan salut:promote-alumni` sukses tanpa error._                    |

|                                  Manajemen Keamanan & Ganti Sandi Mandiri                                   |                                    Antarmuka Kuesioner Tracer Study Alumni                                    |
| :---------------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------------: |
| <img src="./laporan_screenshots/laporan6_06_change_password_app.png" width="400" alt="Ubah Sandi Mobile" /> | <img src="./laporan_screenshots/laporan6_07_tracer_study_app.png" width="400" alt="Kuesioner Tracer Study" /> |
|                 _Fitur pengubahan kata sandi mandiri berenkripsi Bcrypt langsung dari HP._                  |           _Form pelacakan alumni: Bekerja (DUDI), Kuliah (PTN/PTS), Wirausaha, atau Mencari Kerja._           |

---

### E. Dashboard Web Admin & Analitik Kejuruan SMK

Dashboard berbasis Web responsif yang dirancang untuk pihak manajemen sekolah dengan analitik grafik **Chart.js** (berjalan 100% _offline-ready_ tanpa dependensi CDN):

<div align="center">
  <img src="./laporan_screenshots/laporan6_08_webadmin_smk_analytics.png" width="850" alt="Dashboard Web Admin Analitik SMK" />
  <p><i>Dashboard Analitik Kejuruan SMK: Visualisasi Siswa per Jurusan (TKJ, RPL, Multimedia), Distribusi Tracer Study Alumni, Top Kampus Favorit, dan Top Industri Mitra.</i></p>
</div>

**Keadaan terkini (27 November 2026).**

- **Beranda publik** (`salut_web_admin/index.html`): profil SMK Negeri 1 Liwa dengan hero dua lapis (foto sekolah + ilustrasi siswa), visi-misi dan prestasi dari situs resmi sekolah, jurusan, karya siswa, ekstrakurikuler, serta kontak dan peta. Tombol **Masuk** membuka `login.html`.
- **Panel admin/guru**: login dan 8 halaman bertema **Crystal Soft** (gelap bawaan, tema terang lewat tombol di pojok kanan atas). Rincian desain ada di [`salut_web_admin/DESIGN.md`](./salut_web_admin/DESIGN.md).

_Tangkapan layar di bagian ini masih dari tampilan lama._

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
├── laporan_screenshots/            # Tangkapan layar untuk laporan & README
├── Laporan_Lengkap_Sistem_SALUT_dan_Instalasi_Terbaru.docx  # Master dokumen laporan komprehensif
├── start_salut.bat                 # Menjalankan backend & penjadwal, lalu membuka beranda
├── DATA_LOGIN_SALUT.example.txt    # Contoh data login, password disamarkan
├── _privat/                        # Data login asli, lokal saja, tidak masuk git
└── README.md                       # Dokumentasi Repositori ini
```

---

## 🚀 6. Panduan Instalasi & Menjalankan Sistem

### Kebutuhan Perangkat Lunak (_Prerequisites_)

- **PHP** &ge; 8.2 & **Composer** &ge; 2.6
- **MySQL / MariaDB** (via XAMPP atau standalone)
- **Node.js** &ge; 18.x (opsional untuk tools frontend)
- **Flutter SDK** &ge; 3.24.x & **Android Studio / VS Code**
- **Web Browser Modern** (Google Chrome / Microsoft Edge)

---

### Langkah 1: Setup Basis Data & Backend Laravel

1. Aktifkan **MySQL** dari XAMPP Control Panel, lalu buat database `salut_db` lewat phpMyAdmin.
2. Siapkan backend:
   ```bash
   cd salut_backend
   composer install
   cp .env.example .env
   php artisan key:generate
   php artisan jwt:secret
   php artisan storage:link
   ```
3. Buat tabel. Tambahkan `--seed` **hanya pada database baru** untuk mengisi akun dan data contoh:
   ```bash
   php artisan migrate --seed
   ```

> ⚠️ **`UserSeeder` mengosongkan tabel `users` dan tabel terkait.** Jangan jalankan `db:seed`, `migrate --seed`, atau `migrate:fresh` pada database yang datanya ingin dipertahankan.

---

### Langkah 2: Menjalankan Backend dan Web Admin

Di Windows dengan XAMPP, jalankan `start_salut.bat` dari root proyek. Skrip ini mengecek MySQL di port 3306, menjalankan `php artisan serve` di port 8000 dan `php artisan schedule:work` di jendela terpisah, lalu membuka beranda `salut_web_admin/index.html`.

Cara manual:

```bash
cd salut_backend
php artisan serve --port=8000
php artisan schedule:work   # di terminal lain
```

Lalu buka `salut_web_admin/index.html` (beranda / landing page profil sekolah) di browser; tombol **Masuk** membuka `login.html` untuk admin dan guru. Jika alamat backend berbeda, ubah `API_BASE` di `salut_web_admin/js/config.js`.

---

### Langkah 3: Menjalankan Aplikasi Mobile (Flutter)

1. Hubungkan perangkat smartphone Android melalui kabel data (dengan mode _USB Debugging_ aktif) atau nyalakan Android Emulator.
2. Buka terminal baru pada root folder `apps_sekolah`:
   ```bash
   flutter pub get
   ```
3. Verifikasi kesiapan sistem:
   ```bash
   flutter doctor
   ```
4. Jalankan aplikasi pada perangkat. Alamat backend ditentukan lewat `--dart-define=API_BASE_URL=...` (tanpa opsi ini: emulator Android memakai `http://10.0.2.2:8000/api`, Web/Windows memakai `http://localhost:8000/api`):
   ```bash
   # HP asli lewat kabel USB: teruskan port 8000 laptop ke HP, lalu pakai 127.0.0.1
   adb reverse tcp:8000 tcp:8000
   flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api

   # HP asli lewat Wi-Fi yang sama: jalankan backend dengan --host=0.0.0.0, lalu pakai IP laptop
   flutter run --dart-define=API_BASE_URL=http://<IP-laptop>:8000/api
   ```
   `adb` ada di `<Android SDK>/platform-tools`. Jika kabel USB dicabut, jalur `adb reverse` ikut putus dan login dari HP gagal.

---

### Langkah 4: Menjalankan Pengujian

```bash
cd salut_backend && php artisan test      # tes backend; memakai SQLite di memori, TIDAK menyentuh database MySQL
cd .. && flutter analyze                  # analisis kode Flutter
flutter test                              # tes widget (splash, lalu login)
```

Jika konfigurasi sudah di-cache, jalankan `php artisan config:clear` sebelum `php artisan test`.

---

### Langkah 5: Build Release dan Pasang ke HP

```bash
flutter build apk --release --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

- Hasil build ada di `build/app/outputs/flutter-apk/app-release.apk` (±61 MB pada 16 November 2026; batas proyek 120 MB).
- `install -r` menimpa aplikasi yang sudah ada **tanpa menghapus data** (sesi login tetap tersimpan). Itu hanya berhasil jika tanda tangan sama; build release saat ini masih memakai kunci debug (`android/app/build.gradle.kts`).
- Alamat backend **tertanam saat build**. Untuk dipakai tanpa kabel atau di server sungguhan, build ulang dengan `API_BASE_URL` yang sesuai (lihat bagian 10).

---

## 🔑 7. Akun Pengujian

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

## 🌐 8. Dokumentasi Ringkas Endpoint REST API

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

### Dashboard: `GET /api/admin/stats`

Mengembalikan angka global (`total_siswa`, `total_alumni`, `total_guru`, `prestasi_pending`, `prestasi_approved`, `prestasi_rejected`, `tracer_filled`, `total_kompetensi`), data lama (`siswa_per_jurusan`, `tracer_status`, `top_kampus`, `top_industri`), dan data widget prestasi/kompetensi: `prestasi_status`, `prestasi_per_tingkat`, `prestasi_per_tahun`, `top_siswa`, `prestasi_terbaru`, `rekap_jurusan`, `kompetensi_per_tahun`, `kompetensi_per_level`, `filter_options`.

Filter opsional: `?tahun=2025&tingkat=Nasional&jurusan=RPL`. Filter berlaku untuk widget prestasi; angka global dan rekap jurusan tidak ikut terfilter, dan tren per tahun mengabaikan filter `tahun`. Akses: Admin dan Guru.

### Penyimpanan Dokumen

Dokumen disimpan di disk privat (`storage/app/private`) dengan struktur `angkatan_{tahun}/nisn_{nisn}/...` dan hanya bisa diunduh lewat endpoint berproteksi JWT. Folder `public/storage` tidak boleh berisi dokumen rahasia.

---

## 🔔 9. Setup Push Notification (FCM)

**Status saat ini:** kode sudah lengkap, tetapi kredensial Firebase belum dipasang dan pengiriman belum pernah diuji ke Firebase sungguhan. Tanpa kredensial, aplikasi dan backend tetap berjalan, lalu mencatat `[FCM]` di log.

- **Penerima:** `lib/services/fcm_service.dart` mendaftarkan token perangkat ke server.
- **Pengirim:** `salut_backend/app/Services/FcmService.php` memberi tahu siswa saat `salut:promote-alumni` atau tombol promosi admin mengubah statusnya menjadi alumni.

Langkah mengaktifkan penerima di Android:

1. Buat proyek di [Firebase Console](https://console.firebase.google.com), lalu tambahkan aplikasi Android dengan package name `com.example.apps_sekolah`.
2. Unduh `google-services.json` ke `android/app/`.
3. Tambahkan plugin di `android/settings.gradle.kts`, pada blok `plugins`:
   ```kotlin
   id("com.google.gms.google-services") version "4.4.2" apply false
   ```
4. Tambahkan plugin di `android/app/build.gradle.kts`, pada blok `plugins`:
   ```kotlin
   id("com.google.gms.google-services")
   ```
5. Jalankan `flutter clean`, lalu `flutter run`. Log `FCM Token: ...` menandakan penerima sudah aktif.

Langkah mengaktifkan pengirim di backend:

1. Di Firebase Console, buka **Project settings > Service accounts**, lalu pilih **Generate new private key**.
2. Simpan file JSON itu **di luar folder proyek**, karena file ini tidak boleh masuk git.
3. Tambahkan path-nya ke `salut_backend/.env`:
   ```env
   FIREBASE_CREDENTIALS=C:/rahasia/firebase-adminsdk.json
   ```

---

## 🛡️ 10. Panduan Produksi

Sesuaikan `salut_backend/.env` di server:

```env
APP_ENV=production
APP_DEBUG=false
APP_URL=https://api.sekolah.sch.id
LOG_LEVEL=warning
DB_USERNAME=salut_app
DB_PASSWORD=isi-password-yang-kuat
FILESYSTEM_DISK=local
CORS_ALLOWED_ORIGINS=https://admin.sekolah.sch.id
```

Daftar periksa:

- [ ] Buat `APP_KEY` dan `JWT_SECRET` baru khusus server: `php artisan key:generate` dan `php artisan jwt:secret`.
- [ ] Pakai pengguna database khusus berpassword, bukan `root` tanpa password.
- [ ] Batasi CORS. Saat `APP_ENV=production`, hanya origin di `CORS_ALLOWED_ORIGINS` yang diizinkan, sehingga web admin harus dibuka dari domain tersebut, bukan dari `file://`.
- [ ] Jangan jalankan seeder. Buat akun admin asli dan jangan pakai akun uji.
- [ ] Pakai HTTPS, ubah `API_BASE` di `salut_web_admin/js/config.js`, dan build APK dengan `--dart-define=API_BASE_URL=https://...`.
- [ ] Ganti kata sandi semua akun uji (lihat bagian 7) dan pastikan `APP_DEBUG=false`.
- [ ] Jalankan `php artisan storage:link` dan `php artisan config:cache`.
- [ ] Daftarkan `php artisan schedule:run` tiap menit di cron atau Task Scheduler.

Jika konfigurasi sudah di-cache, jalankan `php artisan config:clear` sebelum `php artisan test`.

---

## 📈 11. Milestone & Riwayat Pembaruan

Catatan rinci per sesi ada di `progres.txt`.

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
