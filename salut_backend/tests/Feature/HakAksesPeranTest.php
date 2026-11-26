<?php

namespace Tests\Feature;

use App\Models\Achievement;
use App\Models\GraduationDoc;
use App\Models\SkillCompetency;
use App\Models\TracerStudy;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;
use Tymon\JWTAuth\Facades\JWTAuth;

/**
 * Hak akses 4 peran (siswa, alumni, guru, admin) pada SEMUA endpoint yang dipakai aplikasi Android & Web Admin,
 * plus kepemilikan data, akun nonaktif, perpanjangan token, batas login, dan keamanan impor/ekspor CSV.
 */
class HakAksesPeranTest extends TestCase
{
    private User $admin, $guru, $siswa, $siswaLain, $alumni;

    protected function setUp(): void
    {
        parent::setUp();
        if (DB::connection()->getDriverName() !== 'sqlite' || DB::connection()->getDatabaseName() !== ':memory:') {
            $this->fail('Tes dibatalkan: koneksi bukan SQLite in-memory.');
        }
        $this->artisan('migrate');
        Storage::fake('local');
        RateLimiter::clear('login');

        $this->admin     = $this->buatUser('admin', '0000000101');
        $this->guru      = $this->buatUser('guru', '0000000102');
        $this->siswa     = $this->buatUser('siswa', '0000000103', ['angkatan' => 2026, 'class_name' => 'XII TKJ 1', 'jurusan' => 'TKJ']);
        $this->siswaLain = $this->buatUser('siswa', '0000000104', ['angkatan' => 2026, 'class_name' => 'XII RPL 1', 'jurusan' => 'RPL']);
        $this->alumni    = $this->buatUser('alumni', '0000000105', ['angkatan' => 2025, 'class_name' => 'XII TKJ 1', 'jurusan' => 'TKJ']);
    }

    private function buatUser(string $role, string $nisn, array $data = []): User
    {
        return User::create(array_merge([
            'name' => "Uji $role $nisn", 'nisn' => $nisn, 'email' => "$nisn@uji.test",
            'password' => Hash::make('rahasia123'), 'role' => $role, 'is_active' => true,
        ], $data));
    }

    private function sebagai(User $user): self
    {
        return $this->withHeader('Authorization', 'Bearer ' . JWTAuth::fromUser($user));
    }

    /** [method, url, peran yang BOLEH] — peran lain wajib ditolak 403 */
    private function daftarEndpoint(): array
    {
        $s = $this->siswa->id;
        $prestasi = Achievement::create(['user_id' => $s, 'nama_kegiatan' => 'Lomba', 'penyelenggara' => 'Dinas', 'tingkat' => 'Provinsi', 'peringkat' => 'Juara 1', 'tahun' => 2026]);
        $skill = SkillCompetency::create(['user_id' => $s, 'guru_id' => $this->guru->id, 'nama_kompetensi' => 'Crimping']);
        $AG = ['admin', 'guru'];
        return [
            ['GET', '/api/admin/stats', $AG],
            ['GET', '/api/admin/users', $AG],
            ['POST', '/api/admin/users', ['admin']],
            ['POST', '/api/admin/users/import-csv', ['admin']],
            ['GET', '/api/admin/alumni/export', ['admin']],
            ['GET', '/api/admin/alumni/tahun-lulus', ['admin']],
            ['GET', '/api/admin/alumni/rekap-export', ['admin']],
            ['GET', '/api/admin/achievements', $AG],
            ['PATCH', "/api/admin/achievements/{$prestasi->id}/validate", $AG],
            ['GET', '/api/admin/tracer-studies', $AG],
            ['GET', '/api/admin/tracer-studies/export-csv', ['admin']],
            ['GET', '/api/admin/schedules', ['admin']],
            ['POST', '/api/admin/schedules', ['admin']],
            ['GET', '/api/admin/arsip-alumni', ['admin']],
            ['GET', "/api/admin/arsip/$s", ['admin']],
            ['GET', '/api/admin/skills/stats', $AG],
            ['GET', '/api/guru/rapor/students', $AG],
            ['GET', "/api/guru/rapor/students/$s", $AG],
            ['POST', "/api/guru/rapor/students/$s", $AG],
            ['GET', '/api/guru/skills/students', $AG],
            ['GET', "/api/guru/skills/$s", $AG],
            ['POST', '/api/guru/skills', $AG],
            ['DELETE', "/api/guru/skills/{$skill->id}", $AG],
            ['POST', '/api/arsip', ['admin']],
        ];
    }

    public function test_setiap_endpoint_admin_dan_guru_menolak_peran_lain(): void
    {
        $pengguna = ['admin' => $this->admin, 'guru' => $this->guru, 'siswa' => $this->siswa, 'alumni' => $this->alumni];
        $gagal = [];
        foreach ($this->daftarEndpoint() as [$method, $url, $boleh]) {
            foreach ($pengguna as $peran => $user) {
                $status = $this->sebagai($user)->json($method, $url)->status();
                $diizinkan = !in_array($status, [401, 403], true);
                if ($diizinkan !== in_array($peran, $boleh, true)) {
                    $gagal[] = "$method $url sebagai $peran -> $status";
                }
            }
        }
        $this->assertSame([], $gagal, "Hak akses tidak sesuai:\n" . implode("\n", $gagal));
    }

    public function test_tanpa_token_semua_endpoint_terlindungi_ditolak(): void
    {
        foreach ([['GET', '/api/profile'], ['GET', '/api/prestasi'], ['GET', '/api/arsip'], ['GET', '/api/tracer-study'],
                  ['GET', '/api/rapor/my'], ['GET', '/api/skills/my'], ['GET', '/api/admin/stats']] as [$m, $u]) {
            $this->json($m, $u)->assertStatus(401);
        }
    }

    public function test_data_pribadi_hanya_milik_sendiri(): void
    {
        Achievement::create(['user_id' => $this->siswaLain->id, 'nama_kegiatan' => 'Rahasia Orang Lain', 'penyelenggara' => 'X', 'tingkat' => 'Nasional', 'peringkat' => '1', 'tahun' => 2026]);
        $this->sebagai($this->siswa)->getJson('/api/prestasi')->assertOk()->assertDontSee('Rahasia Orang Lain');

        TracerStudy::create(['user_id' => $this->alumni->id, 'status' => 'Bekerja', 'nama_instansi' => 'PT Alumni']);
        $this->sebagai($this->siswa)->getJson('/api/tracer-study')->assertOk()->assertJson(['has_filled' => false]);
    }

    public function test_dokumen_arsip_dan_sertifikat_tidak_bisa_diunduh_orang_lain(): void
    {
        Storage::disk('local')->put('angkatan_2025/nisn_0000000105/ijazah.pdf', 'PDF');
        $doc = GraduationDoc::create(['user_id' => $this->alumni->id, 'doc_type' => 'ijazah', 'title' => 'Ijazah', 'file_path' => 'angkatan_2025/nisn_0000000105/ijazah.pdf']);
        $this->sebagai($this->siswa)->get("/api/arsip/{$doc->id}/download")->assertForbidden();
        $this->sebagai($this->guru)->get("/api/arsip/{$doc->id}/download")->assertForbidden();
        $this->sebagai($this->alumni)->get("/api/arsip/{$doc->id}/download")->assertOk();
        $this->sebagai($this->admin)->get("/api/arsip/{$doc->id}/download")->assertOk();

        Storage::disk('local')->put('angkatan_2026/nisn_0000000103/sertifikat/a.pdf', 'PDF');
        $p = Achievement::create(['user_id' => $this->siswa->id, 'nama_kegiatan' => 'L', 'penyelenggara' => 'P', 'tingkat' => 'Provinsi', 'peringkat' => '1', 'tahun' => 2026, 'sertifikat_path' => 'angkatan_2026/nisn_0000000103/sertifikat/a.pdf']);
        $this->sebagai($this->siswaLain)->get("/api/prestasi/{$p->id}/sertifikat")->assertForbidden();
        $this->sebagai($this->alumni)->get("/api/prestasi/{$p->id}/sertifikat")->assertForbidden();
        $this->sebagai($this->guru)->get("/api/prestasi/{$p->id}/sertifikat")->assertOk();
    }

    public function test_akun_nonaktif_langsung_kehilangan_akses_dan_tidak_bisa_perpanjang_token(): void
    {
        $token = JWTAuth::fromUser($this->siswa);
        $this->siswa->update(['is_active' => false]);
        $this->withHeader('Authorization', "Bearer $token")->getJson('/api/profile')->assertStatus(401);
        $this->withHeader('Authorization', "Bearer $token")->postJson('/api/refresh')->assertStatus(401);
    }

    public function test_token_kedaluwarsa_bisa_diperpanjang_lalu_dipakai(): void
    {
        $token = JWTAuth::fromUser($this->siswa);
        $this->travel(61)->minutes();
        $this->withHeader('Authorization', "Bearer $token")->getJson('/api/profile')->assertStatus(401);
        $baru = $this->withHeader('Authorization', "Bearer $token")->postJson('/api/refresh')->assertOk()->json('token');
        $this->withHeader('Authorization', "Bearer $baru")->getJson('/api/profile')->assertOk();
    }

    public function test_login_dibatasi_setelah_lima_kali_salah(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/login', ['nisn' => '0000000101', 'password' => 'salahsalah'])->assertStatus(401);
        }
        $this->postJson('/api/login', ['nisn' => '0000000101', 'password' => 'salahsalah'])->assertStatus(429);
    }

    public function test_guru_tidak_bisa_melihat_daftar_admin(): void
    {
        $this->sebagai($this->guru)->getJson('/api/admin/users?role=admin')->assertStatus(422);
        $this->sebagai($this->admin)->getJson('/api/admin/users?role=admin')->assertOk();
    }

    public function test_rapor_dan_skill_hanya_untuk_akun_siswa(): void
    {
        $data = ['semester' => 1, 'average_score' => 80, 'academic_year' => 2026];
        $this->sebagai($this->guru)->postJson("/api/guru/rapor/students/{$this->admin->id}", $data)->assertNotFound();
        $this->sebagai($this->guru)->postJson('/api/guru/rapor/students/99999', $data)->assertNotFound();
        $this->sebagai($this->guru)->postJson("/api/guru/rapor/students/{$this->siswa->id}", $data)->assertOk();

        $this->sebagai($this->guru)->postJson('/api/guru/skills', ['user_id' => $this->admin->id, 'nama_kompetensi' => 'X'])->assertStatus(422);
        $this->sebagai($this->guru)->postJson('/api/guru/skills', ['user_id' => $this->siswa->id, 'nama_kompetensi' => 'X'])->assertCreated();
    }

    public function test_impor_csv_menolak_baris_berbahaya_dan_mengisi_jurusan(): void
    {
        $csv = "Nama,NISN,Email,Role,Kelas,Angkatan,HP\n"
             . "Siswa Baru,0000000201,,siswa,X TKJ 2,2026,\n"
             . "Penyusup,0000000202,,admin,,,\n"          // admin tidak boleh lewat CSV
             . "NISN Salah,12345,,siswa,X RPL 1,2026,\n"   // bukan 10 digit
             . "Dobel,0000000101,,siswa,,,\n";             // NISN sudah ada
        $file = UploadedFile::fake()->createWithContent('siswa.csv', $csv);
        $res = $this->sebagai($this->admin)->post('/api/admin/users/import-csv', ['file' => $file], ['Accept' => 'application/json'])->assertOk();

        $this->assertCount(1, $res->json('accounts'));
        $this->assertCount(3, $res->json('skipped'));
        $this->assertSame('TKJ', User::where('nisn', '0000000201')->value('jurusan'));
        $this->assertFalse(User::where('nisn', '0000000202')->exists());
    }

    public function test_tracer_study_hanya_bisa_diisi_alumni(): void
    {
        $isian = ['status' => 'Bekerja', 'nama_instansi' => 'PT Contoh'];
        foreach ([$this->siswa, $this->guru, $this->admin] as $u) {
            $this->sebagai($u)->postJson('/api/tracer-study', $isian)->assertForbidden();
        }
        $this->sebagai($this->alumni)->postJson('/api/tracer-study', $isian)->assertCreated();
        $this->assertSame(1, TracerStudy::count());
    }

    public function test_ekspor_alumni_per_tahun_lulus_dan_rekap(): void
    {
        $this->alumni->update(['graduation_date' => '2025-05-20']);
        $lain = $this->buatUser('alumni', '0000000106', ['angkatan' => 2024, 'graduation_date' => '2024-05-20', 'jurusan' => 'RPL']);
        TracerStudy::create(['user_id' => $this->alumni->id, 'status' => 'Kuliah / Melanjutkan Studi', 'nama_kampus' => 'Unila']);

        $csv = $this->sebagai($this->admin)->get('/api/admin/alumni/export?tahun=2025')->assertOk()->getContent();
        $this->assertStringContainsString($this->alumni->nisn, $csv);
        $this->assertStringNotContainsString($lain->nisn, $csv);           // lulusan 2024 tidak ikut
        $this->assertStringContainsString('Kuliah / Melanjutkan Studi', $csv);

        $semua = $this->sebagai($this->admin)->get('/api/admin/alumni/export')->assertOk()->getContent();
        $this->assertLessThan(strpos($semua, $lain->nisn), strpos($semua, $this->alumni->nisn)); // 2025 sebelum 2024

        $this->sebagai($this->admin)->getJson('/api/admin/alumni/tahun-lulus')->assertOk()
            ->assertJsonPath('data.0.tahun', 2025)->assertJsonPath('data.1.tahun', 2024);

        $baris = array_map('str_getcsv', explode("
", trim(substr($this->sebagai($this->admin)->get('/api/admin/alumni/rekap-export')->getContent(), 3))));
        $kepala = array_flip($baris[0]);
        $r2025 = collect($baris)->firstWhere(0, '2025');
        $this->assertSame('1', $r2025[$kepala['Jumlah Alumni']]);
        $this->assertSame('1', $r2025[$kepala['TKJ']]);
        $this->assertSame('1', $r2025[$kepala['Kuliah']]);
        $this->assertSame('100%', $r2025[$kepala['% Sudah Mengisi Tracer']]);
        $this->assertSame('2', end($baris)[$kepala['Jumlah Alumni']]);     // baris TOTAL
        $this->sebagai($this->admin)->get('/api/admin/alumni/export?tahun=abcd')->assertStatus(302); // tahun tidak valid ditolak
    }

    public function test_ekspor_csv_menetralkan_rumus_excel(): void
    {
        TracerStudy::create(['user_id' => $this->alumni->id, 'status' => 'Bekerja', 'nama_instansi' => '=HYPERLINK("http://jahat","klik")']);
        $csv = $this->sebagai($this->admin)->get('/api/admin/tracer-studies/export-csv')->assertOk()->getContent();
        $this->assertStringContainsString("'=HYPERLINK", $csv);
        $this->assertStringNotContainsString(',=HYPERLINK', $csv);
        $this->assertStringNotContainsString(",'-", $csv);                    // tanda kosong tetap '-', tanpa apostrof
        $this->assertStringContainsString('"=""0000000105"""', $csv);        // NISN tetap teks di Excel (nol depan aman)
    }
}
