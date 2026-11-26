import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/neon_kit.dart';

/// Splash v2 - tema "Crystal Neon" (animasi bawaan Flutter, tanpa package baru).
///
/// Alur (±4,2 detik):
///  1. Gambar crystal fade-in dan kamera mendekat pelan, partikel neon naik
///  2. Logo SALUT muncul seperti hologram (tersapu garis pindai cyan)
///  3. Tagline + badge sekolah muncul, garis progres neon terisi
///  4. Kamera "menerjang" ke dalam kristal → kilatan → terbuka ke Login
class SplashPageV2 extends StatefulWidget {
  const SplashPageV2({super.key});

  @override
  State<SplashPageV2> createState() => _SplashPageV2State();
}

class _SplashPageV2State extends State<SplashPageV2>
    with TickerProviderStateMixin {
  static const _holdDuration = Duration(milliseconds: 3400);

  late final AnimationController _intro;
  late final AnimationController _cam;
  late final AnimationController _loop;
  late final AnimationController _dive;

  late final Animation<double> _bgFade;
  late final Animation<double> _reveal;
  late final Animation<double> _taglineAnim;
  late final Animation<double> _badgeAnim;

  bool _precached = false;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _cam = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4400),
    );
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat();
    _dive = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    CurvedAnimation seg(double a, double b, Curve c) => CurvedAnimation(
      parent: _intro,
      curve: Interval(a, b, curve: c),
    );

    _bgFade = seg(0.0, 0.22, Curves.easeOut);
    _reveal = seg(0.20, 0.62, Curves.easeInOut);
    _taglineAnim = seg(0.58, 0.80, Curves.easeOutCubic);
    _badgeAnim = seg(0.70, 0.92, Curves.easeOutCubic);

    _intro.forward();
    _cam.forward();
    _run();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    // Muat gambar lebih dulu agar tidak berkedip saat animasi berjalan
    precacheImage(
      AssetImage(Neon.imageFor(MediaQuery.of(context).size)),
      context,
    );
  }

  Future<bool> _isLoggedIn() async {
    try {
      return await AuthService().isLoggedIn();
    } catch (_) {
      return false;
    }
  }

  Future<void> _run() async {
    final loggedInFuture = _isLoggedIn();
    await Future.delayed(_holdDuration);
    final loggedIn = await loggedInFuture;
    if (!mounted) return;
    await _dive.forward(); // kamera menerjang masuk ke kristal
    if (!mounted) return;
    Get.offAllNamed(loggedIn ? AppRoutes.dashboard : AppRoutes.login);
  }

  @override
  void dispose() {
    _intro.dispose();
    _cam.dispose();
    _loop.dispose();
    _dive.dispose();
    super.dispose();
  }

  Widget _fadeUp(Animation<double> a, Widget child, {double dy = 0.4}) {
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, dy),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final wide = Neon.isWide(size);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Latar siang hari yang cerah → ikon status bar gelap
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Neon.navy,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ── 1. Latar crystal: kamera mendekat, lalu menerjang masuk ──────
            FadeTransition(
              opacity: _bgFade,
              child: AnimatedBuilder(
                animation: Listenable.merge([_cam, _dive]),
                builder: (context, child) {
                  final cam =
                      1.04 + 0.12 * Curves.easeOut.transform(_cam.value);
                  final dive =
                      1 + 1.9 * Curves.easeInCubic.transform(_dive.value);
                  return Transform.scale(scale: cam * dive, child: child);
                },
                child: Image.asset(
                  Neon.imageFor(size),
                  fit: BoxFit.cover,
                  alignment: wide ? Alignment.center : const Alignment(0, -0.1),
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: Neon.navy),
                ),
              ),
            ),

            // ── 2. Vignette gelap supaya teks tetap terbaca ──────────────────
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.2),
                    radius: 1.15,
                    colors: [
                      Colors.transparent,
                      Neon.navy.withValues(alpha: 0.32),
                    ],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Neon.navy.withValues(alpha: 0.30),
                      Neon.navy.withValues(alpha: 0.88),
                    ],
                    stops: const [0.0, 0.50, 0.72, 1.0],
                  ),
                ),
              ),
            ),

            // ── 3. Partikel neon ─────────────────────────────────────────────
            IgnorePointer(
              child: FadeTransition(
                opacity: _bgFade,
                child: NeonParticles(animation: _loop),
              ),
            ),

            // ── 3b. Garis pindai hologram ────────────────────────────────────
            _buildScanLine(size),

            // ── 4. Konten: teks ──────────────────────────────
            AnimatedBuilder(
              animation: _dive,
              builder: (context, child) {
                final d = Curves.easeIn.transform(_dive.value);
                return Opacity(
                  opacity: (1 - d * 1.6).clamp(0.0, 1.0),
                  child: Transform.scale(scale: 1 + 0.35 * d, child: child),
                );
              },
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Logo SALUT sudah ada di menara pada gambar latar, jadi
                      // di sini hanya teks di area bawah yang gelap.
                      const Spacer(),
                      _fadeUp(
                        _taglineAnim,
                        const Text(
                          'Sistem Arsip Kelulusan & Tracer Study Terpadu',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Color(0xCC000000), blurRadius: 8),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _fadeUp(
                        _badgeAnim,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Neon.ink.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Neon.violet.withValues(alpha: 0.55),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Neon.violet.withValues(alpha: 0.35),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: const Text(
                            'SMK NEGERI 1 LIWA',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                              color: Color(0xFFE0E7FF),
                            ),
                          ),
                        ),
                        dy: 0.6,
                      ),
                      const SizedBox(height: 28),
                      _buildProgress(),
                      const SizedBox(height: 14),
                      FadeTransition(
                        opacity: _badgeAnim,
                        child: const Text(
                          'SALUT v1.0.0',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),

            // ── 5. Kilatan saat kamera menembus kristal ──────────────────────
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _dive,
                builder: (context, _) {
                  final o = Curves.easeIn.transform(
                    ((_dive.value - 0.3) / 0.7).clamp(0.0, 1.0),
                  );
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

  /// Garis pindai cyan menyapu seluruh pemandangan dari landasan ke atas
  /// (efek hologram), meninggalkan jejak cahaya tipis di bawahnya.
  Widget _buildScanLine(Size size) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _reveal,
        builder: (context, _) {
          final p = _reveal.value;
          if (p <= 0 || p >= 1) return const SizedBox.shrink();
          final y = size.height * (1 - p);
          final fade = math.sin(p * math.pi).clamp(0.0, 1.0);
          return Opacity(
            opacity: fade,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: y,
                  height: size.height * 0.16,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Neon.cyan.withValues(alpha: 0.30),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: y - 1,
                  height: 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Neon.cyan.withValues(alpha: 0.95),
                          Colors.white,
                          Neon.cyan.withValues(alpha: 0.95),
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Neon.cyan.withValues(alpha: 0.85),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgress() {
    return FadeTransition(
      opacity: _taglineAnim,
      child: SizedBox(
        width: 160,
        height: 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: AnimatedBuilder(
            animation: _intro,
            builder: (context, _) => Stack(
              children: [
                Container(color: Colors.white.withValues(alpha: 0.10)),
                FractionallySizedBox(
                  widthFactor: Curves.easeInOut.transform(_intro.value),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Neon.violet, Neon.indigo, Neon.cyan],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Neon.cyan.withValues(alpha: 0.6),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
