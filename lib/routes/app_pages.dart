import 'package:get/get.dart';

import '../pages/splash_page.dart';
import '../pages/splash_page_v2.dart';
import '../pages/login_page.dart';
import '../pages/login_page_v2.dart';
import '../pages/dashboard_page.dart';
import '../pages/prestasi_page.dart';
import '../pages/tracer_page.dart';
import '../pages/profile_page.dart';
import '../pages/arsip_page.dart';
import '../pages/skills_page.dart';
import '../pages/change_password_page.dart' as change_pw;

import '../controllers/dashboard_controller.dart';
import '../controllers/prestasi_controller.dart';
import '../controllers/tracer_controller.dart';
import '../controllers/profile_controller.dart';
import '../controllers/skills_controller.dart';

import 'app_routes.dart';

/// Mendaftarkan seluruh halaman beserta binding controller-nya.
/// Binding memastikan controller di-inject tepat saat halaman diakses,
/// dan di-dispose otomatis saat halaman ditutup (memory-efficient).
/// Saklar tampilan: true = splash & login baru (beranimasi),
/// false = kembali ke tampilan lama. Cukup ubah satu nilai ini.
const bool kUseNewAuthUi = true;

abstract class AppPages {
  AppPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => kUseNewAuthUi ? const SplashPageV2() : const SplashPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => kUseNewAuthUi ? const LoginPageV2() : const LoginPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DashboardController>(() => DashboardController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.prestasi,
      page: () => const PrestasiPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<PrestasiController>(() => PrestasiController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.tracer,
      page: () => const TracerPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<TracerController>(() => TracerController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ProfileController>(() => ProfileController());
      }),
      transition: Transition.rightToLeft,
    ),
    // REQ-F-09: Halaman Arsip Dokumen Alumni
    GetPage(
      name: AppRoutes.arsip,
      page: () => const ArsipPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.skills,
      page: () => const SkillsPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SkillsController>(() => SkillsController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.changePassword,
      page: () => const change_pw.ChangePasswordPage(),
      transition: Transition.rightToLeft,
    ),
  ];
}
