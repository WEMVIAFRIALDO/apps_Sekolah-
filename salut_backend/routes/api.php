<?php
use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\ArsipController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PrestasiController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\TracerStudyController;
use App\Http\Controllers\Api\SkillController;
use Illuminate\Support\Facades\Route;

// ─── Public Routes (tidak perlu JWT) ─────────────────────────────────────────
Route::post('/login',   [AuthController::class, 'login'])->middleware('throttle:login');
// Perpanjang token yang baru kedaluwarsa (masih dalam JWT_REFRESH_TTL); akun nonaktif ditolak di AuthController::refresh
Route::post('/refresh', [AuthController::class, 'refresh'])->middleware('throttle:30,1');

// ─── Protected Routes (wajib JWT Bearer Token) ───────────────────────────────
// Pakai JwtMiddleware milik proyek (bukan alias 'jwt.auth' bawaan paket) supaya akun nonaktif ikut ditolak
Route::middleware(\App\Http\Middleware\JwtMiddleware::class)->group(function () {
    Route::post('/logout',  [AuthController::class, 'logout']);

    // Profil
    Route::prefix('profile')->group(function () {
        Route::get('/',           [ProfileController::class, 'show']);
        Route::patch('/',         [ProfileController::class, 'update']);
        Route::patch('/password', [ProfileController::class, 'changePassword']);
        Route::patch('/fcm-token', [ProfileController::class, 'updateFcmToken']);
    });

    // Prestasi Siswa (REQ-F-03, REQ-NF-03)
    Route::prefix('prestasi')->group(function () {
        Route::get('/',                          [PrestasiController::class, 'index']);
        Route::post('/',                         [PrestasiController::class, 'store']);
        Route::get('/{achievement}/sertifikat',  [PrestasiController::class, 'downloadSertifikat']);
    });

    // Arsip Digital Alumni (REQ-F-06, REQ-NF-01)
    Route::prefix('arsip')->group(function () {
        Route::get('/',                            [ArsipController::class, 'index']);
        Route::post('/',                           [ArsipController::class, 'store']);
        Route::get('/{graduationDoc}/download',    [ArsipController::class, 'download']);
    });

    // Tracer Study (REQ-F-08)
    Route::prefix('tracer-study')->group(function () {
        Route::get('/',  [TracerStudyController::class, 'show']);
        Route::post('/', [TracerStudyController::class, 'store']);
    });

    // Admin & Guru Panel
    Route::prefix('admin')->group(function () {
        Route::get('/stats',                                    [AdminController::class, 'stats']);
        // Manajemen Pengguna (REQ-F-02)
        Route::get('/users',                                    [AdminController::class, 'listUsers']);
        Route::post('/users',                                   [AdminController::class, 'createUser']);
        Route::post('/users/import-csv',                        [AdminController::class, 'importCsv']);
        Route::patch('/users/{user}/promote',                   [AdminController::class, 'promoteToAlumni']);
        Route::get('/alumni/export',                            [AdminController::class, 'exportAlumni']);
        Route::get('/alumni/tahun-lulus',                       [AdminController::class, 'tahunLulusAlumni']);
        Route::get('/alumni/rekap-export',                      [AdminController::class, 'rekapAlumniExport']);
        // Validasi Prestasi (REQ-F-04)
        Route::get('/achievements',                             [AdminController::class, 'listAchievements']);
        Route::patch('/achievements/{achievement}/validate',    [AdminController::class, 'validateAchievement']);
        // Tracer Study Rekapitulasi (REQ-F-10)
        Route::get('/tracer-studies',                          [AdminController::class, 'listTracerStudies']);
        Route::get('/tracer-studies/export-csv',               [AdminController::class, 'exportTracerCsv']);
        // Jadwal Kelulusan (REQ-F-07)
        Route::get('/schedules',                               [AdminController::class, 'listSchedules']);
        Route::post('/schedules',                              [AdminController::class, 'createSchedule']);
        // Arsip Siswa (REQ-F-09)
        Route::get('/arsip-alumni',                            [AdminController::class, 'listAlumniArsip']);
        Route::get('/arsip/{id}',                              [AdminController::class, 'getStudentArsip']);
    });

    // Guru Panel
    Route::prefix('guru')->group(function () {
        Route::get('/rapor/students',                          [\App\Http\Controllers\Api\RaporController::class, 'getSiswaList']);
        Route::get('/rapor/students/{id}',                     [\App\Http\Controllers\Api\RaporController::class, 'getStudentRapor']);
        Route::post('/rapor/students/{id}',                    [\App\Http\Controllers\Api\RaporController::class, 'storeRapor']);
        // Skill Raport Guru
        Route::get('/skills/students',                         [SkillController::class, 'getStudents']);
        Route::get('/skills/{userId}',                         [SkillController::class, 'getByStudent']);
        Route::post('/skills',                                 [SkillController::class, 'store']);
        Route::delete('/skills/{id}',                          [SkillController::class, 'destroy']);
    });

    // Nilai Rapor Siswa & Alumni (dashboard mobile)
    Route::get('/rapor/my', [\App\Http\Controllers\Api\RaporController::class, 'myRapor']);

    // Skill Raport Siswa & Alumni (Portofolio Mandiri / SKPI)
    Route::prefix('skills')->group(function () {
        Route::get('/my',                                      [SkillController::class, 'mySkills']);
    });

    // Admin Skill Stats
    Route::get('/admin/skills/stats',                          [SkillController::class, 'stats']);
});