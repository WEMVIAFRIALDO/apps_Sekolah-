<?php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Achievement;
use App\Models\TracerStudy;
use App\Models\User;
use App\Models\SkillCompetency;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Tymon\JWTAuth\Facades\JWTAuth;

/** Endpoint khusus Admin dan Guru */
class AdminController extends Controller
{
    /**
     * GET /api/admin/users — Daftar semua pengguna dengan filter role, kelas, angkatan, search
     * Digunakan oleh students.html
     */
    public function listUsers(Request $request): JsonResponse
    {
        $caller = JWTAuth::user();
        if (!$caller->isAdmin() && !$caller->isGuru()) {
            return response()->json(['message' => 'Tidak diizinkan.'], 403);
        }

        $query = User::query()->orderBy('name');

        // Filter role
        $bolehDilihat = $caller->isAdmin() ? ['siswa', 'alumni', 'guru', 'admin'] : ['siswa', 'alumni', 'guru'];
        if ($request->filled('role')) {
            if (!in_array($request->role, $bolehDilihat, true)) {
                return response()->json(['message' => 'Filter role tidak dikenal.'], 422);
            }
            $query->where('role', $request->role);
        } else {
            // Default: tampilkan siswa, alumni, guru (bukan admin)
            $query->whereIn('role', ['siswa', 'alumni', 'guru']);
        }

        // Filter kelas
        if ($request->filled('class_name')) {
            $query->where('class_name', $request->class_name);
        }

        // Filter angkatan
        if ($request->filled('angkatan')) {
            $query->where('angkatan', $request->angkatan);
        }

        // Search nama / NISN
        if ($request->filled('search')) {
            $q = $request->search;
            $query->where(function ($sub) use ($q) {
                $sub->where('name', 'like', "%{$q}%")
                    ->orWhere('nisn', 'like', "%{$q}%");
            });
        }

        $perPage = min(max((int) $request->get('per_page', 50), 1), 200);
        $paginated = $query->select(
            'id','name','nisn','role','phone','class_name','angkatan','graduation_date','is_active','created_at'
        )->paginate($perPage);

        return response()->json(['success' => true, 'data' => $paginated]);
    }

    /**
     * GET /api/admin/tracer-studies — Rekapitulasi Tracer Study semua alumni
     * REQ-F-10
     */
    public function listTracerStudies(Request $request): JsonResponse
    {
        $caller = JWTAuth::user();
        if (!$caller->isAdmin() && !$caller->isGuru()) {
            return response()->json(['message' => 'Tidak diizinkan.'], 403);
        }

        $query = TracerStudy::with('user:id,name,nisn,angkatan,class_name,graduation_date')
            ->orderBy('created_at', 'desc');

        // Filter angkatan
        if ($request->filled('angkatan')) {
            $query->whereHas('user', fn($u) => $u->where('angkatan', $request->angkatan));
        }

        // Filter status
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $perPage = (int) $request->get('per_page', 50);
        $paginated = $query->paginate($perPage);

        // Hitung ringkasan
        $summary = [
            'total'        => TracerStudy::count(),
            'kuliah'       => TracerStudy::where('status', 'like', 'Kuliah%')->count(),
            'bekerja'      => TracerStudy::where('status', 'Bekerja')->count(),
            'wirausaha'    => TracerStudy::where('status', 'Wirausaha')->count(),
            'lainnya'      => TracerStudy::whereNotIn('status', ['Bekerja', 'Wirausaha'])
                                         ->where('status', 'not like', 'Kuliah%')->count(),
        ];

        return response()->json([
            'success' => true,
            'summary' => $summary,
            'data'    => $paginated,
        ]);
    }

    /**
     * GET /api/admin/tracer-studies/export-csv — Export CSV Tracer Study
     * REQ-F-10
     */
    public function exportTracerCsv(Request $request): Response
    {
        $caller = JWTAuth::user();
        if (!$caller->isAdmin()) {
            abort(403, 'Hanya Admin.');
        }

        $query = TracerStudy::with('user:id,name,nisn,angkatan,class_name,graduation_date')
            ->orderBy('created_at', 'desc');

        if ($request->filled('angkatan')) {
            $query->whereHas('user', fn($u) => $u->where('angkatan', $request->angkatan));
        }

        $rows = [['No', 'Nama', 'NISN', 'Angkatan', 'Kelas', 'Status Pasca-Lulus', 'Instansi', 'Kota', 'Jabatan/Prodi', 'Tahun Masuk']];
        foreach ($query->get() as $i => $r) {
            $u = $r->user;
            $rows[] = [$i + 1, $u->name ?? '-', self::teks($u->nisn), $u->angkatan ?? '-', $u->class_name ?? '-', $r->status,
                       $r->nama_instansi ?? '-', $r->kota ?? '-', $r->jabatan ?? $r->prodi ?? '-', $r->tahun_masuk ?? '-'];
        }
        $csv = self::csv($rows);

        $filename = 'Tracer_Study_SALUT_' . date('Y-m-d') . '.csv';
        return response($csv, 200, [
            'Content-Type'        => 'text/csv; charset=UTF-8',
            'Content-Disposition' => "attachment; filename={$filename}",
        ]);
    }

    /**
     * GET /api/admin/alumni/export — Export CSV data seluruh alumni
     * Digunakan oleh tombol "Export Alumni CSV" di students.html
     */
    /** Tahun lulus alumni: tahun tanggal lulus, atau angkatan bila tanggal lulus kosong. */
    private static function tahunLulus(User $u): ?int
    {
        return $u->graduation_date?->year ?? ($u->angkatan ? (int) $u->angkatan : null);
    }

    /** Kelompok status tracer study untuk rekap (sama dengan ringkasan di halaman Tracer). */
    private static function kelompokTracer(?string $status): string
    {
        if ($status === null) return 'Belum mengisi';
        if (str_starts_with($status, 'Kuliah')) return 'Kuliah';
        return in_array($status, ['Bekerja', 'Wirausaha', 'Mencari Kerja'], true) ? $status : 'Lainnya';
    }

    private function hanyaAdmin(): void
    {
        if (!JWTAuth::user()->isAdmin()) abort(403, 'Hanya Admin.');
    }

    private static function unduhCsv(array $rows, string $nama): Response
    {
        return response(self::csv($rows), 200, [
            'Content-Type'        => 'text/csv; charset=UTF-8',
            'Content-Disposition' => "attachment; filename={$nama}",
        ]);
    }

    /** GET /api/admin/alumni/tahun-lulus — daftar tahun lulus + jumlah alumni (untuk pilihan di Web Admin) */
    public function tahunLulusAlumni(): JsonResponse
    {
        $this->hanyaAdmin();
        $per = User::where('role', 'alumni')->get()->groupBy(fn ($u) => self::tahunLulus($u) ?? 0)
            ->map->count()->sortKeysDesc();
        return response()->json(['success' => true, 'data' => $per->map(fn ($n, $t) => ['tahun' => $t ?: null, 'jumlah' => $n])->values()]);
    }

    /**
     * GET /api/admin/alumni/export?tahun=2025 — data alumni, dikelompokkan per tahun lulus lalu jurusan.
     * Dipakai sekolah untuk arsip akreditasi & melihat sebaran lulusan (termasuk status tracer study).
     */
    public function exportAlumni(Request $request): Response
    {
        $this->hanyaAdmin();
        $request->validate(['tahun' => 'nullable|digits:4']);
        $tahun = $request->query('tahun') ? (int) $request->query('tahun') : null;

        $alumni = User::where('role', 'alumni')->with('tracerStudy')->get()
            ->filter(fn ($u) => !$tahun || self::tahunLulus($u) === $tahun)
            ->sortBy([fn ($a, $b) => (self::tahunLulus($b) ?? 0) <=> (self::tahunLulus($a) ?? 0), ['jurusan', 'asc'], ['name', 'asc']])
            ->values();

        $rows = [['No', 'Tahun Lulus', 'Nama', 'NISN', 'Jurusan', 'Kelas', 'Tanggal Lulus', 'Email', 'No. HP',
                  'Status Tracer Study', 'Instansi / Kampus', 'Jabatan / Prodi', 'Kota']];
        foreach ($alumni as $i => $u) {
            $t = $u->tracerStudy;
            $rows[] = [$i + 1, self::tahunLulus($u) ?? '-', $u->name, self::teks($u->nisn), $u->jurusan ?? '-', $u->class_name ?? '-',
                       $u->graduation_date?->format('Y-m-d') ?? '-', $u->email ?? '-', $u->phone ?? '-',
                       $t->status ?? 'Belum mengisi', $t->nama_instansi ?? $t->nama_kampus ?? '-',
                       $t->jabatan ?? $t->prodi ?? $t->nama_prodi ?? '-', $t->kota ?? '-'];
        }
        return self::unduhCsv($rows, 'Data_Alumni_' . ($tahun ? "Lulus_{$tahun}_" : 'Semua_') . date('Y-m-d') . '.csv');
    }

    /**
     * GET /api/admin/alumni/rekap-export — rekap per tahun lulus untuk akreditasi:
     * jumlah alumni, per jurusan, sebaran tracer study, dan persentase alumni yang sudah mengisi tracer.
     */
    public function rekapAlumniExport(): Response
    {
        $this->hanyaAdmin();
        $jurusan = ['TKJ', 'RPL', 'Multimedia'];
        $tracer  = ['Bekerja', 'Kuliah', 'Wirausaha', 'Mencari Kerja', 'Lainnya', 'Belum mengisi'];
        $kepala = array_merge(['Tahun Lulus', 'Jumlah Alumni'], $jurusan, ['Jurusan Lain'], $tracer, ['% Sudah Mengisi Tracer']);

        $hitung = function ($grup) use ($jurusan, $tracer) {
            $n = $grup->count();
            $baris = [$n];
            foreach ($jurusan as $j) $baris[] = $grup->where('jurusan', $j)->count();
            $baris[] = $grup->whereNotIn('jurusan', $jurusan)->count();
            $per = $grup->countBy(fn ($u) => self::kelompokTracer($u->tracerStudy?->status));
            foreach ($tracer as $k) $baris[] = $per[$k] ?? 0;
            $baris[] = $n ? round(($n - ($per['Belum mengisi'] ?? 0)) / $n * 100, 1) . '%' : '0%';
            return $baris;
        };

        $alumni = User::where('role', 'alumni')->with('tracerStudy')->get();
        $rows = [$kepala];
        foreach ($alumni->groupBy(fn ($u) => self::tahunLulus($u) ?? 0)->sortKeysDesc() as $t => $grup) {
            $rows[] = array_merge([$t ?: 'Tidak diketahui'], $hitung($grup));
        }
        $rows[] = array_merge(['TOTAL'], $hitung($alumni));
        return self::unduhCsv($rows, 'Rekap_Alumni_per_Tahun_Lulus_' . date('Y-m-d') . '.csv');
    }

    /** GET /api/admin/achievements — Semua prestasi (untuk validasi Guru) */
    public function listAchievements(Request $request): JsonResponse
    {
        $user = JWTAuth::user();
        if (!$user->isGuru() && !$user->isAdmin()) {
            return response()->json(['message' => 'Tidak diizinkan.'], 403);
        }

        $query = Achievement::with('user:id,name,nisn,class_name,angkatan')
            ->orderBy('created_at', 'desc');

        if ($request->has('status')) {
            $query->where('status_validasi', $request->status);
        }

        return response()->json(['success' => true, 'data' => $query->paginate(20)]);
    }

    /**
     * PATCH /api/admin/achievements/{id}/validate
     * REQ-NF-03: Guru memvalidasi prestasi siswa.
     */
    public function validateAchievement(Request $request, Achievement $achievement): JsonResponse
    {
        $guru = JWTAuth::user();
        if (!$guru->isGuru() && !$guru->isAdmin()) {
            return response()->json(['message' => 'Tidak diizinkan.'], 403);
        }

        $request->validate([
            'status'  => 'required|in:Approved,Rejected',
            'catatan' => 'nullable|string',
        ]);

        $achievement->update([
            'status_validasi' => $request->status,
            'catatan'         => $request->catatan,
            'validated_by'    => $guru->id,
            'validated_at'    => now(),
        ]);

        return response()->json([
            'success' => true,
            'message' => "Prestasi berhasil di-{$request->status}.",
        ]);
    }

    /**
     * POST /api/admin/users — Tambah siswa baru (Admin only)
     */
    public function createUser(Request $request): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin()) {
            return response()->json(['message' => 'Hanya Admin.'], 403);
        }

        $validated = $request->validate([
            'name'       => 'required|string|max:100',
            'nisn'       => 'required|digits:10|unique:users,nisn',
            'email'      => 'nullable|email|unique:users,email',
            'password'   => 'required|min:6',
            'role'       => 'required|in:siswa,alumni,guru,admin',
            'class_name' => 'nullable|string|max:20',
            'angkatan'   => 'nullable|digits:4',
            'phone'      => 'nullable|string|max:20',
        ]);

        $user = User::create([
            ...$validated,
            'jurusan'  => self::jurusanDariKelas($validated['class_name'] ?? null),
            // Kolom email NOT NULL: bila dikosongkan, isi otomatis dengan {nisn}@salut.sch.id
            'email'    => $validated['email'] ?? "{$validated['nisn']}@salut.sch.id",
            'password' => Hash::make($validated['password']),
            'school'   => 'SMK Negeri 1 Liwa',
        ]);

        return response()->json([
            'success' => true,
            'message' => "Akun {$validated['role']} berhasil dibuat.",
            'data'    => ['id' => $user->id, 'name' => $user->name, 'nisn' => $user->nisn],
        ], 201);
    }

    /**
     * POST /api/admin/users/import-csv — Import data siswa massal
     */
    public function importCsv(Request $request): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin()) {
            return response()->json(['message' => 'Hanya Admin.'], 403);
        }

        $request->validate([
            'file' => 'required|file|mimes:csv,txt|max:2048',
        ]);

        $handle = fopen($request->file('file')->getRealPath(), 'r');
        fgetcsv($handle); // lewati header
        $accounts = [];   // akun yang dibuat + kata sandi sementara (ditampilkan sekali ke admin)
        $skipped  = [];   // baris yang dilewati beserta alasannya
        $baris = 1;

        DB::transaction(function () use ($handle, &$accounts, &$skipped, &$baris) {
            $nisnDiFile = [];
            while (($row = fgetcsv($handle)) !== false) {
                $baris++;
                // Kolom CSV: Nama, NISN, Email, Role, Kelas, Angkatan, No HP
                if (count(array_filter($row, fn ($v) => trim((string) $v) !== '')) === 0) continue; // baris kosong
                if (count($row) < 7) { $skipped[] = "Baris $baris: kolom kurang dari 7."; continue; }
                $data = [
                    'name'       => trim($row[0]),
                    'nisn'       => trim($row[1]),
                    'email'      => trim($row[2]) ?: null,
                    'role'       => strtolower(trim($row[3])) ?: 'siswa',
                    'class_name' => trim($row[4]) ?: null,
                    'angkatan'   => trim($row[5]) ?: null,
                    'phone'      => trim($row[6]) ?: null,
                ];
                $v = Validator::make($data, [
                    'name'       => 'required|string|max:100',
                    'nisn'       => 'required|digits:10|unique:users,nisn',
                    'email'      => 'nullable|email|unique:users,email',
                    'role'       => 'required|in:siswa,alumni,guru', // akun admin tidak boleh dibuat lewat CSV
                    'class_name' => 'nullable|string|max:20',
                    'angkatan'   => 'nullable|digits:4',
                    'phone'      => 'nullable|string|max:20',
                ]);
                if ($v->fails() || isset($nisnDiFile[$data['nisn']])) {
                    $skipped[] = "Baris $baris: " . ($v->fails() ? $v->errors()->first() : 'NISN dobel di dalam file.');
                    continue;
                }
                $nisnDiFile[$data['nisn']] = true;

                $tempPassword = $this->generateTempPassword();
                $user = User::create([
                    ...$data,
                    // Kolom email NOT NULL: bila kosong, isi otomatis dengan {nisn}@salut.sch.id
                    'email'    => $data['email'] ?? "{$data['nisn']}@salut.sch.id",
                    'password' => Hash::make($tempPassword), // acak per akun; hanya hash yang disimpan
                    'jurusan'  => self::jurusanDariKelas($data['class_name']),
                    'school'   => 'SMK Negeri 1 Liwa',
                ]);
                $accounts[] = ['name' => $user->name, 'nisn' => $user->nisn, 'email' => $user->email, 'role' => $user->role, 'password' => $tempPassword];
            }
        });
        fclose($handle);
        $importedCount = count($accounts);

        // Berisi kata sandi sementara: jangan biarkan perantara menyimpan respons ini.
        return response()->json([
            'success'  => true,
            'message'  => "Berhasil mengimpor $importedCount data." . ($skipped ? ' ' . count($skipped) . ' baris dilewati.' : ''),
            'accounts' => $accounts,
            'skipped'  => $skipped,
        ])->header('Cache-Control', 'no-store');
    }

    /** Jurusan dari nama kelas, mis. "XII TKJ 1" -> "TKJ". Null bila tidak dikenali. */
    private static function jurusanDariKelas(?string $kelas): ?string
    {
        if (!$kelas) return null;
        foreach (['TKJ' => '/\bTKJ\b/i', 'RPL' => '/\bRPL\b/i', 'Multimedia' => '/\b(MM|Multimedia)\b/i'] as $j => $pola) {
            if (preg_match($pola, $kelas)) return $j;
        }
        return null;
    }

    /** Angka berawalan nol (NISN) ditulis ="..." supaya Excel tidak membuang nol di depan. */
    private static function teks(?string $angka): string
    {
        return $angka !== null && preg_match('/^\d+$/', $angka) ? '="' . $angka . '"' : ($angka ?? '-');
    }

    /** Ubah baris data menjadi teks CSV: kutip & tanda petik di-escape, isian berawalan = + - @ diberi ' agar tidak dijalankan Excel. */
    private static function csv(array $rows): string
    {
        $out = fopen('php://temp', 'r+');
        foreach ($rows as $row) {
            fputcsv($out, array_map(function ($v) {
                $v = (string) ($v ?? '-');
                if (preg_match('/^="\d+"$/', $v)) return $v;        // NISN sebagai teks, dibuat server sendiri (lihat teks())
                if ($v === '-' || is_numeric($v)) return $v;        // tanda kosong & angka biasa bukan rumus
                return preg_match('/^[=+\-@\t\r]/', $v) ? "'" . $v : $v;
            }, $row));
        }
        rewind($out);
        $csv = stream_get_contents($out);
        fclose($out);
        return "\xEF\xBB\xBF" . $csv; // BOM agar Excel membaca UTF-8
    }

    /**
     * Kata sandi sementara acak (10 karakter, tanpa huruf/angka yang mudah tertukar: 0 O 1 l I).
     * Memakai random_int (CSPRNG).
     */
    private function generateTempPassword(int $length = 10): string
    {
        $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
        $max = strlen($alphabet) - 1;
        $password = '';
        for ($i = 0; $i < $length; $i++) {
            $password .= $alphabet[random_int(0, $max)];
        }
        return $password;
    }

    /**
     * PATCH /api/admin/users/{id}/promote
     * REQ-F-07: Transisi manual Siswa → Alumni oleh Admin.
     * (Otomatis dijalankan via cron job saat jadwal pengumuman tiba)
     */
    public function promoteToAlumni(User $user, \App\Services\FcmService $fcm): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin()) {
            return response()->json(['message' => 'Hanya Admin.'], 403);
        }

        if (!$user->isSiswa()) {
            return response()->json(['message' => 'User bukan Siswa Aktif.'], 422);
        }

        $user->update(['role' => 'alumni', 'graduation_date' => now()]);

        $fcm->send(
            [$user->fcm_token],
            'Selamat, kamu telah lulus',
            'Status akunmu kini Alumni. Buka SALUT untuk melihat arsip dokumen dan mengisi tracer study.'
        );

        return response()->json([
            'success' => true,
            'message' => "{$user->name} berhasil dipromosikan menjadi Alumni.",
        ]);
    }

    /** GET /api/admin/stats — Dashboard statistik untuk web admin (termasuk metrik SMK lengkap) */
    public function stats(Request $request): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin() && !$admin->isGuru()) {
            return response()->json(['message' => 'Tidak diizinkan.'], 403);
        }

        // ── Filter opsional untuk widget prestasi (?tahun=2025&tingkat=Nasional&jurusan=RPL) ──
        $fTahun   = $request->query('tahun');
        $fTingkat = $request->query('tingkat');
        $fJurusan = $request->query('jurusan');
        $achievements = function (bool $pakaiTahun = true) use ($fTahun, $fTingkat, $fJurusan) {
            $q = Achievement::query();
            if ($pakaiTahun && $fTahun)  $q->where('tahun', (int) $fTahun);
            if ($fTingkat)               $q->where('tingkat', $fTingkat);
            if ($fJurusan)               $q->whereHas('user', fn ($u) => $u->where('jurusan', $fJurusan));
            return $q;
        };
        $tingkatRank = [
            'Kecamatan / Kabupaten' => 1, 'Kota / Madya' => 2, 'Provinsi' => 3,
            'Nasional' => 4, 'Internasional' => 5,
        ];

        // 1. Siswa aktif per jurusan
        $siswaPerJurusan = User::where('role', 'siswa')
            ->selectRaw('COALESCE(jurusan, "Lainnya") as jurusan, COUNT(*) as total')
            ->groupBy('jurusan')
            ->orderBy('total', 'desc')
            ->get();

        // 2. Lulusan / Alumni per jurusan
        $lulusanPerJurusan = User::where('role', 'alumni')
            ->selectRaw('COALESCE(jurusan, "Lainnya") as jurusan, COUNT(*) as total')
            ->groupBy('jurusan')
            ->orderBy('total', 'desc')
            ->get();

        // 3. Rekapitulasi Tracer Study (Kuliah vs Bekerja vs Wirausaha vs Mencari Kerja)
        $tracerStatus = TracerStudy::selectRaw('status, COUNT(*) as total')
            ->groupBy('status')
            ->orderBy('total', 'desc')
            ->get();

        // 4. Sebaran Kampus (Top 5)
        $topKampus = TracerStudy::where(function($q) {
                $q->whereNotNull('nama_kampus')->orWhereNotNull('nama_instansi');
            })
            ->where('status', 'like', '%Kuliah%')
            ->selectRaw('COALESCE(nama_kampus, nama_instansi) as kampus, COUNT(*) as total')
            ->groupBy('kampus')
            ->orderBy('total', 'desc')
            ->limit(5)
            ->get();

        // 5. Sebaran Industri / Bidang Kerja (Top 5)
        $topIndustri = TracerStudy::whereNotNull('bidang_industri')
            ->selectRaw('bidang_industri, COUNT(*) as total')
            ->groupBy('bidang_industri')
            ->orderBy('total', 'desc')
            ->limit(5)
            ->get();

        // ── Widget prestasi (mengikuti filter tahun/tingkat/jurusan bila diberikan) ──
        // 6. Status validasi
        $prestasiStatus = $achievements()
            ->selectRaw('status_validasi as status, COUNT(*) as total')
            ->groupBy('status_validasi')
            ->get();

        // 7. Prestasi tervalidasi per tingkat
        $prestasiPerTingkat = $achievements()
            ->where('status_validasi', 'Approved')
            ->selectRaw('tingkat, COUNT(*) as total')
            ->groupBy('tingkat')
            ->get()
            ->sortByDesc(fn ($r) => $tingkatRank[$r->tingkat] ?? 0)
            ->values();

        // 8. Tren per tahun prestasi (tidak memakai filter tahun, agar garisnya tetap utuh)
        $prestasiPerTahun = $achievements(false)
            ->selectRaw("tahun, COUNT(*) as diajukan, SUM(CASE WHEN status_validasi = 'Approved' THEN 1 ELSE 0 END) as disetujui")
            ->groupBy('tahun')
            ->orderBy('tahun')
            ->get();

        // 9. Siswa berprestasi (Top 10: jumlah prestasi tervalidasi, tie-break tingkat tertinggi)
        $topSiswa = $achievements()
            ->where('status_validasi', 'Approved')
            ->with('user:id,name,nisn,class_name,jurusan')
            ->get()
            ->groupBy('user_id')
            ->map(function ($items) use ($tingkatRank) {
                $best = $items->sortByDesc(fn ($a) => $tingkatRank[$a->tingkat] ?? 0)->first();
                $u = $items->first()->user;
                return [
                    'nama'              => $u->name ?? '-',
                    'nisn'              => $u->nisn ?? '',
                    'kelas'             => $u->class_name ?? '-',
                    'jurusan'           => $u->jurusan ?? '-',
                    'total'             => $items->count(),
                    'tingkat_tertinggi' => $best->tingkat,
                    'rank_tertinggi'    => $tingkatRank[$best->tingkat] ?? 0,
                ];
            })
            ->sort(fn ($a, $b) => [$b['total'], $b['rank_tertinggi']] <=> [$a['total'], $a['rank_tertinggi']])
            ->take(10)
            ->values();

        // 10. Prestasi terbaru (tervalidasi)
        $prestasiTerbaru = $achievements()
            ->where('status_validasi', 'Approved')
            ->with('user:id,name,class_name')
            ->orderByDesc('validated_at')
            ->orderByDesc('id')
            ->limit(5)
            ->get()
            ->map(fn ($a) => [
                'nama_kegiatan' => $a->nama_kegiatan,
                'nama'          => $a->user->name ?? '-',
                'kelas'         => $a->user->class_name ?? '-',
                'tingkat'       => $a->tingkat,
                'peringkat'     => $a->peringkat,
                'tahun'         => $a->tahun,
            ]);

        // 11. Rekap per jurusan (siswa, alumni, prestasi tervalidasi)
        $rekapJurusan = User::whereIn('role', ['siswa', 'alumni'])
            ->whereNotNull('jurusan')
            ->distinct()
            ->pluck('jurusan')
            ->sort()
            ->values()
            ->map(function ($j) {
                $siswa  = User::where('role', 'siswa')->where('jurusan', $j)->count();
                $alumni = User::where('role', 'alumni')->where('jurusan', $j)->count();
                $prest  = Achievement::where('status_validasi', 'Approved')
                    ->whereHas('user', fn ($u) => $u->where('jurusan', $j))->count();
                return ['jurusan' => $j, 'siswa' => $siswa, 'alumni' => $alumni, 'prestasi' => $prest];
            });

        // 12. Kompetensi keahlian
        $kompetensiPerTahun = SkillCompetency::selectRaw('COALESCE(tahun_pelajaran, "-") as tahun_pelajaran, COUNT(*) as total')
            ->groupBy('tahun_pelajaran')->orderBy('tahun_pelajaran')->get();
        $kompetensiPerLevel = SkillCompetency::selectRaw('level, COUNT(*) as total')
            ->groupBy('level')->get();

        // 13. Pilihan untuk panel filter
        $filterOptions = [
            'tahun'   => Achievement::query()->distinct()->orderByDesc('tahun')->pluck('tahun')->values(),
            'tingkat' => array_keys($tingkatRank),
            'jurusan' => User::whereIn('role', ['siswa', 'alumni'])->whereNotNull('jurusan')
                ->distinct()->orderBy('jurusan')->pluck('jurusan')->values(),
        ];

        return response()->json([
            'success' => true,
            'data' => [
                'total_siswa'          => User::where('role','siswa')->count(),
                'total_alumni'         => User::where('role','alumni')->count(),
                'total_guru'           => User::where('role','guru')->count(),
                'prestasi_pending'     => Achievement::where('status_validasi','Pending')->count(),
                'prestasi_approved'    => Achievement::where('status_validasi','Approved')->count(),
                'prestasi_rejected'    => Achievement::where('status_validasi','Rejected')->count(),
                'tracer_filled'        => TracerStudy::count(),
                'total_kompetensi'     => SkillCompetency::count(),
                'siswa_per_jurusan'    => $siswaPerJurusan,
                'lulusan_per_jurusan'  => $lulusanPerJurusan,
                'tracer_status'        => $tracerStatus,
                'top_kampus'           => $topKampus,
                'top_industri'         => $topIndustri,
                // Widget dashboard baru (prestasi mengikuti filter opsional)
                'prestasi_status'      => $prestasiStatus,
                'prestasi_per_tingkat' => $prestasiPerTingkat,
                'prestasi_per_tahun'   => $prestasiPerTahun,
                'top_siswa'            => $topSiswa,
                'prestasi_terbaru'     => $prestasiTerbaru,
                'rekap_jurusan'        => $rekapJurusan,
                'kompetensi_per_tahun' => $kompetensiPerTahun,
                'kompetensi_per_level' => $kompetensiPerLevel,
                'filter_options'       => $filterOptions,
            ],
        ]);
    }

    /**
     * GET /api/admin/schedules — Lihat jadwal kelulusan
     */
    public function listSchedules(): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin()) {
            return response()->json(['message' => 'Hanya Admin.'], 403);
        }

        $schedules = \App\Models\GraduationSchedule::orderBy('angkatan', 'desc')->get();
        return response()->json(['success' => true, 'data' => $schedules]);
    }

    /**
     * POST /api/admin/schedules — Set jadwal kelulusan baru
     */
    public function createSchedule(Request $request): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin()) {
            return response()->json(['message' => 'Hanya Admin.'], 403);
        }

        $validated = $request->validate([
            'angkatan' => 'required|integer',
            'graduation_date' => 'required|date'
        ]);

        $schedule = \App\Models\GraduationSchedule::updateOrCreate(
            ['angkatan' => $validated['angkatan']],
            ['graduation_date' => $validated['graduation_date'], 'status' => 'pending']
        );

        return response()->json([
            'success' => true,
            'message' => 'Jadwal kelulusan berhasil disimpan.',
            'data' => $schedule
        ]);
    }

    /**
     * GET /api/admin/arsip-alumni — Lihat seluruh data alumni dan kelengkapan arsip dokumennya
     */
    public function listAlumniArsip(Request $request): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin()) {
            return response()->json(['message' => 'Hanya Admin.'], 403);
        }

        $query = User::where('role', 'alumni')->with('graduationDocs')->orderBy('angkatan', 'desc')->orderBy('name', 'asc');

        if ($request->filled('angkatan')) {
            $query->where('angkatan', $request->angkatan);
        }

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function($q) use ($s) {
                $q->where('name', 'like', "%{$s}%")->orWhere('nisn', 'like', "%{$s}%");
            });
        }

        $alumni = $query->paginate($request->get('limit', 25));

        return response()->json([
            'success' => true,
            'data' => $alumni,
            'summary' => [
                'total_alumni' => User::where('role', 'alumni')->count(),
                'total_docs'   => \App\Models\GraduationDoc::count(),
                'total_ijazah' => \App\Models\GraduationDoc::where('doc_type', 'ijazah')->count(),
                'total_skl'    => \App\Models\GraduationDoc::where('doc_type', 'skl')->count(),
            ]
        ]);
    }

    /**
     * GET /api/admin/arsip/{id} — Lihat arsip milik siswa tertentu
     */
    public function getStudentArsip($id): JsonResponse
    {
        $admin = JWTAuth::user();
        if (!$admin->isAdmin()) {
            return response()->json(['message' => 'Hanya Admin.'], 403);
        }

        $docs = \App\Models\GraduationDoc::where('user_id', $id)->orderBy('doc_type')->get();
        return response()->json(['success' => true, 'data' => $docs]);
    }
}