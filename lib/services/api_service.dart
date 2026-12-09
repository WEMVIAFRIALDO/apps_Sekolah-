import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response, FormData;

import 'auth_service.dart';

/// Konfigurasi base URL Backend Laravel.
/// - Web / Windows      : http://localhost:8000/api
/// - Emulator Android   : http://10.0.2.2:8000/api (alias localhost laptop)
/// - HP Android asli    : jalankan `php artisan serve --host=0.0.0.0` lalu
///   `flutter run --dart-define=API_BASE_URL=http://<IP-laptop>:8000/api`
const String _kBaseUrlOverride = String.fromEnvironment('API_BASE_URL');
/// - APK release        : otomatis memakai server online (Render).
const String _kProductionUrl = 'https://salut-api-ua1r.onrender.com/api';
final String kBaseUrl = _kBaseUrlOverride.isNotEmpty
    ? _kBaseUrlOverride
    : kReleaseMode
        ? _kProductionUrl
        : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? 'http://10.0.2.2:8000/api'
        : 'http://localhost:8000/api';

/// Singleton HTTP client berbasis Dio.
/// Fitur:
///  - Otomatis menyisipkan Bearer Token JWT di setiap request (Interceptor).
///  - Menangani error 401 (token expired) → redirect ke Login.
///  - Timeout 60 detik (server gratis bisa butuh waktu bangun).
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;
  Dio get dio => _dio;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: kBaseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // ── Interceptor: sisipkan JWT Token otomatis ──────────────────────────
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await AuthService().getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException err, handler) async {
          // Token kadaluarsa / tidak valid → paksa logout ke Login
          // Catatan: JANGAN intercept jika request berasal dari endpoint /login atau /auth
          // karena 401 saat login berarti kredensial salah, bukan token kadaluarsa.
          final requestPath = err.requestOptions.path;
          // /logout juga dikecualikan: 401 di sana berarti token sudah tidak valid,
          // dan ProfileController sendiri yang mengurus pembersihan sesi + navigasi.
          final isLoginEndpoint = requestPath.contains('/login') ||
              requestPath.contains('/auth') ||
              requestPath.contains('/logout') ||
              requestPath.contains('/refresh');

          // Token kedaluwarsa: perpanjang SEKALI lalu ulangi permintaan, supaya siswa tidak keluar tiap jam.
          final sudahDiulang = err.requestOptions.extra['retried'] == true;
          if (err.response?.statusCode == 401 && !isLoginEndpoint && !sudahDiulang) {
            final tokenBaru = await _refreshToken();
            if (tokenBaru != null) {
              final opts = err.requestOptions
                ..extra['retried'] = true
                ..headers['Authorization'] = 'Bearer $tokenBaru';
              if (opts.data is FormData) opts.data = (opts.data as FormData).clone();
              try {
                return handler.resolve(await _dio.fetch(opts));
              } on DioException catch (e) {
                return handler.next(e);
              }
            }
          }

          if (err.response?.statusCode == 401 && !isLoginEndpoint) {
            await AuthService().deleteToken();
            Get.offAllNamed('/login');
            Get.snackbar(
              'Sesi Berakhir',
              'Token Anda telah kadaluarsa. Silakan login kembali.',
              backgroundColor: Colors.red.shade800,
              colorText: Colors.white,
              snackPosition: SnackPosition.TOP,
            );
          }
          return handler.next(err);
        },
      ),
    );
  }

  /// Minta token baru ke POST /refresh. Permintaan yang gagal bersamaan memakai SATU proses perpanjangan,
  /// karena token lama langsung masuk daftar hitam setelah diperpanjang. Null bila gagal (mis. akun nonaktif).
  Future<String?>? _refreshing;
  Future<String?> _refreshToken() {
    return _refreshing ??= () async {
      try {
        final lama = await AuthService().getToken();
        if (lama == null || lama.isEmpty) return null;
        final res = await Dio(BaseOptions(baseUrl: kBaseUrl, headers: {'Accept': 'application/json'}))
            .post('/refresh', options: Options(headers: {'Authorization': 'Bearer $lama'}));
        final baru = (res.data is Map) ? res.data['token'] as String? : null;
        if (baru != null && baru.isNotEmpty) await AuthService().saveToken(baru);
        return baru;
      } catch (_) {
        return null;
      } finally {
        Future.microtask(() => _refreshing = null);
      }
    }();
  }

  // ─── Generic HTTP Methods ──────────────────────────────────────────────────

  /// GET request. Otomatis menyisipkan JWT header.
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// POST request dengan JSON body.
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// POST request dengan multipart/form-data (untuk upload file).
  Future<Response> postMultipart(
    String path, {
    required FormData formData,
  }) async {
    return _dio.post(
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }

  /// Download file dengan JWT Bearer Token sebagai bytes (jalan di Android & Web).
  /// [path]      : Path endpoint relatif terhadap [kBaseUrl], mis. '/arsip/3/download'.
  /// [onProgress]: Callback progress (0.0 – 1.0).
  Future<Uint8List> downloadBytes(
    String path, {
    void Function(double progress)? onProgress,
  }) async {
    final res = await _dio.get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes),
      onReceiveProgress: (received, total) {
        if (total > 0 && onProgress != null) {
          onProgress(received / total);
        }
      },
    );
    return Uint8List.fromList(res.data ?? const []);
  }

  /// Parsing error dari DioException menjadi pesan yang ramah pengguna.
  static String parseError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Koneksi timeout. Periksa jaringan Anda.';
        case DioExceptionType.connectionError:
          return 'Tidak dapat terhubung ke server. Periksa URL atau jaringan.';
        default:
          return 'Terjadi kesalahan. Coba lagi.';
      }
    }
    return error.toString();
  }
}
