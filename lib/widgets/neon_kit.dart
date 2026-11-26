import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Palet & aset bersama untuk Splash dan Login (tema "Crystal Neon").
/// Warna mengikuti gambar crystal_hero_*.jpg dan logo SALUT.
class Neon {
  Neon._();

  static const navy = Color(0xFF050811);
  static const ink = Color(0xFF0F172A);
  static const violet = Color(0xFF8B5CF6);
  static const indigo = Color(0xFF6366F1);
  static const cyan = Color(0xFF22D3EE);
  static const gold = Color(0xFFD4AF37);

  /// Warna kilatan saat kamera "masuk" ke kristal (splash → login).
  static const flash = Color(0xFFDCD2FF);

  // Latar: kampus siang hari + kristal SALUT (salinan teroptimalkan dari
  // hp.jpeg & dekstop_.jpeg, ±340 KB masing-masing).
  static const mobileImage = 'assets/images/bg_hp.jpg';
  static const desktopImage = 'assets/images/bg_desktop.jpg';
  static const logoImage = 'assets/images/logo_salut.png';

  /// Layar lebar (laptop / Chrome / Windows) memakai gambar lanskap.
  static bool isWide(Size size) => size.width >= 700;
  static String imageFor(Size size) =>
      isWide(size) ? desktopImage : mobileImage;
}

/// Partikel cahaya (cyan/violet) yang naik pelan. Ringan: ±26 titik,
/// tanpa blur filter, aman untuk HP spesifikasi rendah.
class NeonParticles extends StatelessWidget {
  /// Animasi looping 0..1 (mis. AnimationController.repeat()).
  final Animation<double> animation;
  final int count;

  const NeonParticles({super.key, required this.animation, this.count = 26});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ParticlePainter(animation, count),
      ),
    );
  }
}

class _Particle {
  final double x, offset, phase, amp, radius;
  final int speed, sway, color;
  _Particle(
    this.x,
    this.offset,
    this.phase,
    this.amp,
    this.radius,
    this.speed,
    this.sway,
    this.color,
  );
}

class _ParticlePainter extends CustomPainter {
  final Animation<double> anim;
  final List<_Particle> _items;

  static const _colors = [Neon.cyan, Color(0xFFA78BFA), Color(0xFFE0E7FF)];

  _ParticlePainter(this.anim, int count)
    : _items = _generate(count),
      super(repaint: anim);

  static List<_Particle> _generate(int n) {
    final r = math.Random(7);
    return List.generate(
      n,
      (_) => _Particle(
        r.nextDouble(),
        r.nextDouble(),
        r.nextDouble() * 2 * math.pi,
        0.01 + r.nextDouble() * 0.03,
        1.2 + r.nextDouble() * 2.2,
        1 + r.nextInt(2), // bilangan bulat → loop mulus
        1 + r.nextInt(2),
        r.nextInt(_colors.length),
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final paint = Paint();
    for (final p in _items) {
      final life = (p.offset + t * p.speed) % 1.0;
      final y = size.height * (1 - life);
      final x =
          size.width *
          (p.x + math.sin(t * 2 * math.pi * p.sway + p.phase) * p.amp);
      final a = math.sin(life * math.pi); // memudar di ujung atas & bawah
      final c = _colors[p.color];
      paint.color = c.withValues(alpha: 0.16 * a);
      canvas.drawCircle(Offset(x, y), p.radius * 3.2, paint);
      paint.color = c.withValues(alpha: 0.85 * a);
      canvas.drawCircle(Offset(x, y), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => false;
}
