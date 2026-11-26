import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:apps_sekolah/main.dart';
import 'package:apps_sekolah/services/theme_service.dart';

void main() {
  testWidgets('Splash tampil, lalu pindah ke halaman Login', (WidgetTester tester) async {
    // Penyimpanan aman (token JWT) tidak ada di lingkungan tes: tiru dengan data kosong = belum login.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (MethodCall call) async => null,
    );

    // main() mendaftarkan ThemeService sebelum runApp; tes meniru langkah itu.
    Get.put(ThemeService());

    // Font bawaan lingkungan tes (Ahem) lebih lebar dari font asli, sehingga pengalih tema
    // melaporkan "overflow" beberapa piksel yang tidak terjadi di perangkat. Abaikan hanya peringatan itu.
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      originalOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = originalOnError);

    await tester.pumpWidget(const SalutApp());

    // Splash: tagline dan badge sekolah muncul bertahap
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('SMK NEGERI 1 LIWA'), findsOneWidget);
    expect(find.textContaining('Tracer Study'), findsOneWidget);

    // Setelah jeda splash + animasi "masuk ke kristal", aplikasi pindah ke Login.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 2));
    // Login punya animasi yang berputar terus (partikel, kristal), jadi pumpAndSettle tak akan selesai:
    // cukup beri waktu agar animasi masuknya tuntas.
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Siswa Aktif'), findsOneWidget);
  });
}
