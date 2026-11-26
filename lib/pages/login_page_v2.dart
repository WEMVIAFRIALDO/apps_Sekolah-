import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Response;
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/neon_kit.dart';
import '../widgets/theme_segmented_switch.dart';

/// Login v2 - tema "Crystal Neon" (animasi bawaan Flutter, tanpa package baru).
///
/// Logika login (JWT, FCM, penyimpanan token) SAMA dengan LoginPage lama;
/// yang baru hanya tampilan & animasi:
///  - Latar crystal melayang pelan + partikel neon (gambar HP / laptop otomatis)
///  - Kilatan dari splash memudar, kartu putih naik dari bawah
///  - Isi kartu muncul berurutan, kolom bercahaya saat difokus
///  - Tombol: mengecil saat ditekan → bulat + spinner → centang + ledakan kilau
///  - Salah login/validasi: kartu bergetar + HP bergetar ringan
class LoginPageV2 extends StatefulWidget {
  const LoginPageV2({super.key});

  @override
  State<LoginPageV2> createState() => _LoginPageV2State();
}

class _LoginPageV2State extends State<LoginPageV2>
    with TickerProviderStateMixin {
  final _nisnController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nisnFocus = FocusNode();
  final _passFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _success = false;
  bool _pressed = false;
  int _activeDotIndex = 0;
  bool _precached = false;

  final _api = ApiService();
  final _auth = AuthService();

  late final AnimationController _enter;
  late final AnimationController _float;
  late final AnimationController _particles;
  late final AnimationController _shake;
  late final AnimationController _burst;
  late final AnimationController _flashIn;
  late final Animation<double> _cardAnim;
  late final List<Animation<double>> _stagger;

  // Pilihan peran hanya label: kredensial TIDAK disimpan di aplikasi (APK bisa dibongkar siapa saja).
  final List<Map<String, String>> _rolePresets = [
    {'title': 'Siswa Aktif', 'nisn': '', 'pass': ''},
    {'title': 'Alumni', 'nisn': '', 'pass': ''},
    {'title': 'Manual', 'nisn': '', 'pass': ''},
  ];

  @override
  void initState() {
    super.initState();

    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);
    _particles = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _flashIn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..forward();

    _cardAnim = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.10, 0.65, curve: Curves.easeOutCubic),
    );
    // 7 elemen kartu: judul, subjudul, peran, NISN, sandi, tombol, footer
    _stagger = List.generate(7, (i) {
      final start = 0.22 + i * 0.07;
      return CurvedAnimation(
        parent: _enter,
        curve: Interval(
          start,
          math.min(start + 0.38, 1.0), // batas Interval maksimal 1.0
          curve: Curves.easeOutCubic,
        ),
      );
    });

    _nisnFocus.addListener(() => setState(() {}));
    _passFocus.addListener(() => setState(() {}));

    _applyPreset(0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    precacheImage(
      AssetImage(Neon.imageFor(MediaQuery.of(context).size)),
      context,
    );
  }

  void _applyPreset(int index) {
    setState(() {
      _activeDotIndex = index;
    });
  }

  void _triggerShake() {
    HapticFeedback.lightImpact();
    _shake.forward(from: 0);
  }

  // ── Logic: Login dengan JWT & Android Keystore (tidak diubah) ─────────────
  Future<void> _handleLogin() async {
    if (_isLoading || _success) return;
    if (!_formKey.currentState!.validate()) {
      _triggerShake();
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        debugPrint("Gagal mengambil FCM token: $e");
      }

      final Map<String, dynamic> requestData = {
        'nisn': _nisnController.text.trim(),
        'password': _passwordController.text,
      };
      if (fcmToken != null) {
        requestData['fcm_token'] = fcmToken;
      }

      // POST /api/login → { token, user: { id, name, nisn, role, ... } }
      final response = await _api.post('/login', data: requestData);

      final data = response.data as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      final role = (user['role'] as String).toLowerCase();
      if (role != 'siswa' && role != 'alumni') {
        // Aplikasi Android khusus siswa & alumni; guru/admin memakai website.
        try { await _api.post('/logout', options: Options(headers: {'Authorization': 'Bearer $token'})); } catch (_) {}
        throw DioException(
          requestOptions: response.requestOptions,
          response: Response(requestOptions: response.requestOptions, statusCode: 403,
              data: {'message': 'Akun guru/admin silakan masuk lewat website SALUT.'}),
        );
      }

      await _auth.saveToken(token);
      await _auth.saveUserInfo(
        role: user['role'] as String,
        nisn: user['nisn'] as String,
        name: user['name'] as String,
        userId: user['id'].toString(),
      );

      // Animasi sukses: centang hijau + ledakan kilau, lalu ke dashboard
      HapticFeedback.mediumImpact();
      if (mounted) setState(() => _success = true);
      _burst.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 800));
      Get.offAllNamed(AppRoutes.dashboard);
    } on DioException catch (e) {
      _triggerShake();
      final msg = ApiService.parseError(e);
      Get.snackbar(
        'Autentikasi Gagal',
        msg,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _float.dispose();
    _particles.dispose();
    _shake.dispose();
    _burst.dispose();
    _flashIn.dispose();
    _nisnFocus.dispose();
    _passFocus.dispose();
    _nisnController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Helper animasi ────────────────────────────────────────────────────────
  Widget _reveal(int i, Widget child) {
    final anim = _stagger[i];
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  // ── Latar crystal ─────────────────────────────────────────────────────────
  Widget _background(Size size, bool wide) {
    return AnimatedBuilder(
      animation: _float,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_float.value);
        // Geser kristal ke atas (HP) / ke kiri (laptop) supaya tidak tertutup kartu
        // Laptop: kristal digeser ke kanan karena kartu ada di kiri
        final dx = (wide ? size.width * 0.10 : 0.0) + (t - 0.5) * 12;
        final dy = (wide ? 0.0 : -size.height * 0.06) + (t - 0.5) * 14;
        final scale = (wide ? 1.30 : 1.10) + t * 0.03;
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Image.asset(
        Neon.imageFor(size),
        fit: BoxFit.cover,
        // Gambar HP simetris: kristal dan logo menara di tengah
        alignment: Alignment.center,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Neon.navy,
          child: Center(
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 80,
              color: Neon.violet.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  // ── Kolom input ───────────────────────────────────────────────────────────
  Widget _field({
    required TextEditingController controller,
    required FocusNode focus,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboard,
    int? maxLength,
    Widget? suffix,
    required String? Function(String?) validator,
  }) {
    final focused = focus.hasFocus;
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: focused
            ? [
                BoxShadow(
                  color: Neon.violet.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focus,
        obscureText: obscure,
        keyboardType: keyboard,
        maxLength: maxLength,
        validator: validator,
        style: const TextStyle(
          color: Neon.ink,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
          filled: true,
          fillColor: const Color(0xFFF1F5F9),
          prefixIcon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              icon,
              key: ValueKey(focused),
              color: focused ? Neon.violet : const Color(0xFF94A3B8),
              size: 21,
            ),
          ),
          suffixIcon: suffix,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: border(Colors.transparent),
          enabledBorder: border(Colors.transparent),
          focusedBorder: border(Neon.violet, 1.6),
          errorBorder: border(const Color(0xFFF43F5E), 1.4),
          focusedErrorBorder: border(const Color(0xFFF43F5E), 1.6),
          errorStyle: const TextStyle(
            color: Color(0xFFE11D48),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ── Pilihan peran (indikator geser) ───────────────────────────────────────
  Widget _roleSelector() {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final segW = box.maxWidth / _rolePresets.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: _activeDotIndex * segW,
                width: segW,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Neon.ink,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Neon.violet.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(_rolePresets.length, (i) {
                  final active = _activeDotIndex == i;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _applyPreset(i);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 250),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? Colors.white
                                : const Color(0xFF64748B),
                          ),
                          child: Text(_rolePresets[i]['title']!),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Tombol masuk ──────────────────────────────────────────────────────────
  Widget _loginButton() {
    final compact = _isLoading || _success;
    return LayoutBuilder(
      builder: (context, box) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Ledakan kilau saat sukses
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _burst,
                  builder: (context, _) =>
                      CustomPaint(painter: _BurstPainter(_burst.value)),
                ),
              ),
            ),
            Center(
              child: AnimatedScale(
                scale: _pressed ? 0.96 : 1.0,
                duration: const Duration(milliseconds: 120),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOutCubic,
                  width: compact ? 52 : box.maxWidth,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(compact ? 26 : 16),
                    gradient: LinearGradient(
                      colors: _success
                          ? const [
                              Color(0xFF10B981),
                              Color(0xFF059669),
                              Color(0xFF34D399),
                            ]
                          : const [Neon.violet, Neon.indigo, Neon.cyan],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_success ? const Color(0xFF10B981) : Neon.violet)
                                .withValues(alpha: 0.45),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Listener(
                    onPointerDown: (_) => setState(() => _pressed = true),
                    onPointerUp: (_) => setState(() => _pressed = false),
                    onPointerCancel: (_) => setState(() => _pressed = false),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: compact ? null : _handleLogin,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, anim) => ScaleTransition(
                              scale: anim,
                              child: FadeTransition(
                                opacity: anim,
                                child: child,
                              ),
                            ),
                            child: _success
                                ? const Icon(
                                    Icons.check_rounded,
                                    key: ValueKey('ok'),
                                    color: Colors.white,
                                    size: 28,
                                  )
                                : _isLoading
                                ? const SizedBox(
                                    key: ValueKey('load'),
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const FittedBox(
                                    key: ValueKey('idle'),
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Masuk',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Colors.white,
                                          size: 19,
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Kartu putih ───────────────────────────────────────────────────────────
  Widget _card() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Neon.violet.withValues(alpha: 0.40),
              blurRadius: 40,
              offset: const Offset(0, -4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Garis neon di tepi atas kartu (bergeser pelan)
            AnimatedBuilder(
              animation: _float,
              builder: (context, _) {
                final s = _float.value * 2 - 1;
                return Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1 + s, 0),
                      end: Alignment(1 + s, 0),
                      colors: const [Neon.violet, Neon.cyan, Neon.violet],
                    ),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _reveal(
                      0,
                      Row(
                        children: [
                          const Text(
                            'Selamat Datang',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: Neon.ink,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Neon.gold,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Neon.gold.withValues(alpha: 0.6),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    _reveal(
                      1,
                      const Text(
                        'Masuk untuk mengakses arsip kelulusan & tracer study.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _reveal(2, _roleSelector()),
                    const SizedBox(height: 14),
                    _reveal(
                      3,
                      _field(
                        controller: _nisnController,
                        focus: _nisnFocus,
                        hint: 'NISN / ID Pengguna',
                        icon: Icons.person_outline_rounded,
                        keyboard: TextInputType.number,
                        maxLength: 10,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'NISN wajib diisi';
                          if (v.length < 10) return 'NISN harus 10 digit';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    _reveal(
                      4,
                      _field(
                        controller: _passwordController,
                        focus: _passFocus,
                        hint: 'Kata Sandi Akun',
                        icon: Icons.lock_outline_rounded,
                        obscure: _obscurePassword,
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Kata sandi wajib diisi';
                          }
                          return null;
                        },
                        suffix: IconButton(
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (c, a) => RotationTransition(
                              turns: Tween<double>(
                                begin: 0.85,
                                end: 1.0,
                              ).animate(a),
                              child: FadeTransition(opacity: a, child: c),
                            ),
                            child: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              key: ValueKey(_obscurePassword),
                              color: const Color(0xFF94A3B8),
                              size: 20,
                            ),
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _reveal(5, _loginButton()),
                    const SizedBox(height: 16),
                    _reveal(
                      6,
                      const Center(
                        child: Text(
                          'SMK NEGERI 1 LIWA  •  SALUT v1.0.0',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final inset = mq.viewInsets.bottom;
    final wide = Neon.isWide(size);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Latar siang hari yang cerah → ikon status bar gelap
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        // Latar tidak ikut mengecil saat keyboard muncul; kartu yang naik sendiri
        resizeToAvoidBottomInset: false,
        backgroundColor: Neon.navy,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Latar crystal + partikel
            _background(size, wide),
            IgnorePointer(child: NeonParticles(animation: _particles)),

            // 2. Gradasi gelap atas & bawah
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Neon.navy.withValues(alpha: 0.10),
                      Colors.transparent,
                      Colors.transparent,
                      Neon.navy.withValues(alpha: 0.50),
                    ],
                    stops: const [0.0, 0.22, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            // 3. Header: brand + pengalih tema
            SafeArea(
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _enter,
                  curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Neon.ink.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Neon.violet.withValues(alpha: 0.30),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                Neon.logoImage,
                                width: 22,
                                height: 22,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.diamond_outlined,
                                      size: 16,
                                      color: Neon.cyan,
                                    ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'SALUT',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.4,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const ThemeSegmentedSwitch(),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 4. Kartu putih: naik dari bawah, bergetar saat gagal
            Align(
              alignment: wide ? Alignment.centerLeft : Alignment.bottomCenter,
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(
                  bottom: inset + (wide ? 0 : 16),
                  left: wide ? size.width * 0.06 : 16,
                  right: 16,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide ? 440 : double.infinity,
                    maxHeight: math.max(
                      200,
                      size.height - inset - mq.padding.top - 76,
                    ),
                  ),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: FadeTransition(
                      opacity: _cardAnim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(_cardAnim),
                        child: AnimatedBuilder(
                          animation: _shake,
                          builder: (context, child) {
                            final v = _shake.value;
                            final dx = math.sin(v * math.pi * 7) * 11 * (1 - v);
                            return Transform.translate(
                              offset: Offset(dx, 0),
                              child: child,
                            );
                          },
                          child: _card(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 5. Sisa kilatan dari splash memudar (kamera baru keluar dari kristal)
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _flashIn,
                builder: (context, _) {
                  final o =
                      1 -
                      Curves.easeOut.transform(_flashIn.value.clamp(0.0, 1.0));
                  if (o <= 0) return const SizedBox.shrink();
                  return Opacity(
                    opacity: o,
                    child: Container(color: Neon.flash),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ledakan kilau kecil (cyan / violet / emas / putih) di sekitar tombol.
class _BurstPainter extends CustomPainter {
  final double t;
  _BurstPainter(this.t);

  static const _colors = [Neon.cyan, Neon.violet, Neon.gold, Colors.white];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    final eased = Curves.easeOutCubic.transform(t);
    final paint = Paint();
    const n = 22;
    for (var i = 0; i < n; i++) {
      final angle = i / n * 2 * math.pi + (i % 3) * 0.18;
      final dist = 26 + eased * (58 + (i % 5) * 14);
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * dist;
      final alpha = (1 - t).clamp(0.0, 1.0);
      final r = (3.4 - 2.2 * t) * (1 + (i % 3) * 0.3);
      final c = _colors[i % _colors.length];
      paint.color = c.withValues(alpha: 0.25 * alpha);
      canvas.drawCircle(pos, r * 2.4, paint);
      paint.color = c.withValues(alpha: alpha);
      canvas.drawCircle(pos, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}
