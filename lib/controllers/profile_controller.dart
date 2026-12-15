import 'package:dio/dio.dart' show Options;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/tracer_controller.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

/// Controller untuk halaman Profil.
/// Menampilkan biodata pengguna dan menangani aksi Logout secara aman.
class ProfileController extends GetxController {
  final _auth = AuthService();

  // ─── Data Profil (Dimuat dari AuthService & Storage) ────────────────────────
  // Nilai awal "-" lalu diisi dari server; dulu berisi data contoh Budi Santoso untuk SEMUA akun.
  var userName = '-'.obs;
  var userNisn = '-'.obs;
  var userEmail = '-'.obs;
  var userPhone = '-'.obs;
  var userSchool = 'SMK Negeri 1 Liwa'.obs;
  var userClass = '-'.obs;
  var userAngkatan = '-'.obs;
  var userRole = 'Siswa'.obs; // nilai: 'Siswa' atau 'Alumni'
  var userJoinDate = '-'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadProfileFromStorage().then((_) => _loadProfileFromServer());
  }

  /// Data lengkap milik akun yang login: GET /api/profile (email, HP, kelas, angkatan, tanggal daftar)
  Future<void> _loadProfileFromServer() async {
    try {
      final res = await ApiService().get('/profile');
      final d = Map<String, dynamic>.from(res.data['data'] as Map);
      String isi(dynamic v) => (v == null || v.toString().trim().isEmpty) ? '-' : v.toString();
      userName.value     = isi(d['name']);
      userNisn.value     = isi(d['nisn']);
      userEmail.value    = isi(d['email']);
      userPhone.value    = isi(d['phone']);
      userSchool.value   = isi(d['school']);
      userClass.value    = isi(d['class']);
      userAngkatan.value = isi(d['angkatan']);
      final gabung = TracerController.formatTanggal(d['joined_at']?.toString());
      userJoinDate.value = gabung.isEmpty ? '-' : gabung;
      final role = d['role']?.toString().toLowerCase();
      if (role != null) userRole.value = role == 'alumni' ? 'Alumni' : 'Siswa';
    } catch (e) {
      debugPrint('Gagal memuat profil: $e');
    }
  }

  /// Membaca info pengguna dari storage yang disimpan saat login
  Future<void> _loadProfileFromStorage() async {
    final name = await _auth.getName();
    final nisn = await _auth.getNisn();
    final role = await _auth.getRole();

    if (name != null && name.isNotEmpty) userName.value = name;
    if (nisn != null && nisn.isNotEmpty) userNisn.value = nisn;
    if (role != null && role.isNotEmpty) {
      userRole.value = role.toLowerCase() == 'alumni' ? 'Alumni' : 'Siswa';
    }
  }

  // ─── Aksi ──────────────────────────────────────────────────────────────────

  /// Navigasi ke halaman Ubah Password
  void handleChangePassword() {
    Get.toNamed(AppRoutes.changePassword);
  }

  /// Logout: hapus token JWT & seluruh data sesi dari Android Keystore, lalu kembali ke Login
  Future<void> handleLogout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar dari Akun'),
        content: const Text(
          'Apakah Anda yakin ingin keluar? Token sesi Anda akan dihapus dari perangkat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Cabut token di server (blacklist JWT). Gagal jaringan/token sudah
      // kadaluarsa tidak boleh menghalangi logout lokal.
      try {
        await ApiService().post(
          '/logout',
          options: Options(
            sendTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
          ),
        );
      } catch (_) {}
      await _auth.clearSession();
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
