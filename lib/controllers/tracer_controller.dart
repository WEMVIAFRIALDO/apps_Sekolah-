import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/tracer_model.dart';
import '../services/api_service.dart';

/// REQ-F-08: Controller Form Dinamis Tracer Study untuk Alumni.
/// Jika status "Bekerja" dipilih → field Perusahaan & Jabatan muncul.
/// Jika status "Kuliah"   dipilih → field Nama Perguruan Tinggi & Prodi muncul.
/// Data dikirim ke endpoint API secara asinkron.
class TracerController extends GetxController {
  // ─── State Form ────────────────────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();

  // Field selalu tampil
  final namaInstansiController  = TextEditingController();
  final kotaController           = TextEditingController();
  final tahunMasukController     = TextEditingController();
  final keteranganController     = TextEditingController();

  // Field kondisional "Bekerja"
  final jabatanController        = TextEditingController();

  // Field kondisional "Kuliah"
  final prodiController          = TextEditingController();

  /// Status aktivitas alumni pasca-lulus (Dynamic Form)
  var selectedStatus = ''.obs;

  /// Jawaban terakhir di server, untuk dipulihkan bila alumni kembali ke status semula
  TracerStudyModel? _tersimpan;
  final statusOptions = [
    'Bekerja',
    'Kuliah / Melanjutkan Studi',
    'Wirausaha',
    'Mencari Kerja',
    'Belum Memutuskan',
  ];

  var isLoading = false.obs;

  /// Sudah pernah mengisi → halaman menampilkan penanda, simpan berarti memperbarui
  var hasFilled = false.obs;
  var terakhirDiisi = ''.obs;

  final _api = ApiService();

  // ─── Getter untuk memutuskan field mana yang tampil ────────────────────────
  bool get isBekerja   => selectedStatus.value == 'Bekerja' || selectedStatus.value == 'Wirausaha';
  bool get isKuliah    => selectedStatus.value == 'Kuliah / Melanjutkan Studi';

  @override
  void onInit() {
    super.onInit();
    loadExistingTracer();
  }

  /// Isi ulang form dengan jawaban yang sudah pernah dikirim (GET /api/tracer-study)
  Future<void> loadExistingTracer() async {
    try {
      final res = await _api.get('/tracer-study');
      if (res.data['has_filled'] != true || res.data['data'] == null) return;

      final raw = Map<String, dynamic>.from(res.data['data']);
      final data = TracerStudyModel.fromJson(raw);
      hasFilled.value = true;
      terakhirDiisi.value = formatTanggal(raw['updated_at']?.toString());
      // Data lama bisa berisi "Kuliah" saja → samakan dengan label opsi
      final status = data.status.startsWith('Kuliah') ? 'Kuliah / Melanjutkan Studi' : data.status;
      if (statusOptions.contains(status)) selectedStatus.value = status;

      _tersimpan = data;
      namaInstansiController.text = data.namaInstansi;
      kotaController.text         = data.kota;
      tahunMasukController.text   = data.tahunMasuk;
      jabatanController.text      = data.jabatan;
      prodiController.text        = data.prodi;
      keteranganController.text   = data.keterangan;
    } catch (e) {
      debugPrint('Error loadExistingTracer: $e');
    }
  }

  // ─── Aksi ──────────────────────────────────────────────────────────────────
  /// Ganti status: kolom khusus status dikosongkan agar nama perusahaan tidak
  /// terbawa menjadi nama kampus; kembali ke status tersimpan → jawaban lama dipulihkan.
  void pilihStatus(String status) {
    if (status == selectedStatus.value) return;
    selectedStatus.value = status;
    final t = _tersimpan;
    final kembali = t != null && (t.status.startsWith('Kuliah') ? 'Kuliah / Melanjutkan Studi' : t.status) == status;
    namaInstansiController.text = kembali ? t.namaInstansi : '';
    jabatanController.text      = kembali ? t.jabatan : '';
    prodiController.text        = kembali ? t.prodi : '';
    tahunMasukController.text   = kembali ? t.tahunMasuk : '';
  }

  Future<void> submitTracerStudy() async {
    if (!formKey.currentState!.validate()) {
      Get.snackbar(
        'Belum lengkap',
        'Lengkapi kolom yang ditandai merah, lalu simpan lagi.',
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (selectedStatus.value.isEmpty) {
      Get.snackbar(
        'Perhatian',
        'Pilih status aktivitas Anda saat ini.',
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;

    try {
      // Buat model payload sesuai SRS
      final payload = TracerStudyModel(
        status:       selectedStatus.value,
        namaInstansi: namaInstansiController.text.trim(),
        kota:         kotaController.text.trim(),
        tahunMasuk:   tahunMasukController.text.trim(),
        jabatan:      jabatanController.text.trim(),
        prodi:        prodiController.text.trim(),
        keterangan:   keteranganController.text.trim(),
      );

      // POST /api/tracer-study (JWT Bearer Token otomatis via interceptor)
      await _api.post('/tracer-study', data: payload.toJson());
      _tersimpan = payload;

      // Dialog (bukan snackbar): Get.back() setelah snackbar hanya menutup snackbar-nya,
      // sehingga dulu pesan langsung hilang dan halaman terlihat diam.
      final sudahPernah = hasFilled.value;
      hasFilled.value = true;
      terakhirDiisi.value = formatTanggal(DateTime.now().toIso8601String());
      isLoading.value = false;
      await Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          icon: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 48),
          title: Text(sudahPernah ? 'Tracer study diperbarui' : 'Tracer study tersimpan'),
          content: Text(sudahPernah
              ? 'Anda sudah pernah mengisi tracer study. Isian lama sudah diganti dengan data terbaru.'
              : 'Terima kasih! Data aktivitas setelah lulus Anda sudah tersimpan dan membantu sekolah memantau lulusannya.'),
          actions: [TextButton(onPressed: () => Get.back(), child: const Text('OK'))],
        ),
        barrierDismissible: false,
      );
      Get.back(); // tutup halaman tracer, kembali ke dashboard
    } on DioException catch (e) {
      Get.snackbar(
        'Gagal Menyimpan',
        ApiService.parseError(e),
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// "2026-11-27T10:00:00Z" -> "27 November 2026"
  static String formatTanggal(String? iso) {
    final t = iso == null ? null : DateTime.tryParse(iso)?.toLocal();
    if (t == null) return '';
    const bulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return '${t.day} ${bulan[t.month - 1]} ${t.year}';
  }

  @override
  void onClose() {
    namaInstansiController.dispose();
    kotaController.dispose();
    tahunMasukController.dispose();
    keteranganController.dispose();
    jabatanController.dispose();
    prodiController.dispose();
    super.onClose();
  }
}
