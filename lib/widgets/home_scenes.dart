import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Fifteen code-drawn animated app theme scenes (no image assets),
/// shown behind every screen, not only Home.
/// The animation is a single slow [AnimationController]; HomeView is only
/// built while the Home tab is selected, so it pauses on other tabs.
enum HomeSceneKind {
  moonStars,
  mosqueNight,
  sunrise,
  sunset,
  kaabaNight,
  desert,
  ocean,
  rain,
  clouds,
  aurora,
  galaxy,
  fireflies,
  mountains,
  forest,
  geometric,
}

class HomeScene {
  const HomeScene(
    this.kind,
    this.nameBn,
    this.nameEn,
    this.colors,
    this.accent,
  );
  final HomeSceneKind kind;
  final String nameBn;
  final String nameEn;
  final List<Color> colors;

  /// Bright accent of this theme: colours the premium AppBar hairline,
  /// bottom-navigation selection, cards and controls on every screen.
  final Color accent;
}

const homeScenes = <HomeScene>[
  HomeScene(HomeSceneKind.moonStars, 'চাঁদ ও তারা', 'Moon & Stars', [
    Color(0xFF071A33),
    Color(0xFF0B3D5C),
    Color(0xFF0B5D3B),
  ], Color(0xFFFFD166)),
  HomeScene(HomeSceneKind.mosqueNight, 'মসজিদের রাত', 'Mosque Night', [
    Color(0xFF04251A),
    Color(0xFF0B5D3B),
    Color(0xFF12805C),
  ], Color(0xFF2EE6A8)),
  HomeScene(HomeSceneKind.sunrise, 'সূর্যোদয়', 'Sunrise', [
    Color(0xFF2B1055),
    Color(0xFFB84A39),
    Color(0xFFF2A541),
  ], Color(0xFFFFB703)),
  HomeScene(HomeSceneKind.sunset, 'সূর্যাস্ত', 'Sunset', [
    Color(0xFF1D1B4B),
    Color(0xFF7B2D5B),
    Color(0xFFE76F51),
  ], Color(0xFFFF8FA3)),
  HomeScene(HomeSceneKind.kaabaNight, 'কাবার রাত', 'Kaaba Night', [
    Color(0xFF050510),
    Color(0xFF14213D),
    Color(0xFF3A2E12),
  ], Color(0xFFE9C46A)),
  HomeScene(HomeSceneKind.desert, 'মরুভূমি', 'Desert', [
    Color(0xFF7A4A12),
    Color(0xFFC98A2D),
    Color(0xFFF2D38A),
  ], Color(0xFFFFD60A)),
  HomeScene(HomeSceneKind.ocean, 'সমুদ্র', 'Ocean Waves', [
    Color(0xFF023047),
    Color(0xFF026B8A),
    Color(0xFF35B6C9),
  ], Color(0xFF48CAE4)),
  HomeScene(HomeSceneKind.rain, 'বৃষ্টি', 'Rain', [
    Color(0xFF1B2A3A),
    Color(0xFF33566E),
    Color(0xFF5B84A3),
  ], Color(0xFF90E0EF)),
  HomeScene(HomeSceneKind.clouds, 'মেঘ', 'Clouds', [
    Color(0xFF3E7CB1),
    Color(0xFF7FB6D9),
    Color(0xFFDCEEF7),
  ], Color(0xFFFFE29A)),
  HomeScene(HomeSceneKind.aurora, 'অরোরা', 'Aurora', [
    Color(0xFF03131F),
    Color(0xFF063B3B),
    Color(0xFF14532D),
  ], Color(0xFF80FFDB)),
  HomeScene(HomeSceneKind.galaxy, 'গ্যালাক্সি', 'Galaxy', [
    Color(0xFF0B0620),
    Color(0xFF2A145E),
    Color(0xFF5B2A86),
  ], Color(0xFFC77DFF)),
  HomeScene(HomeSceneKind.fireflies, 'জোনাকি', 'Fireflies', [
    Color(0xFF04150C),
    Color(0xFF0A2E1A),
    Color(0xFF14532D),
  ], Color(0xFFD9ED92)),
  HomeScene(HomeSceneKind.mountains, 'পাহাড়', 'Mountains', [
    Color(0xFF10243E),
    Color(0xFF2E5E6E),
    Color(0xFF7FB069),
  ], Color(0xFFB7E4C7)),
  HomeScene(HomeSceneKind.forest, 'বন', 'Forest', [
    Color(0xFF06281A),
    Color(0xFF0B4D2E),
    Color(0xFF2E7D4F),
  ], Color(0xFF95D5B2)),
  HomeScene(HomeSceneKind.geometric, 'ইসলামিক নকশা', 'Islamic Geometric', [
    Color(0xFF063D27),
    Color(0xFF0B5D3B),
    Color(0xFF0E7A4D),
  ], Color(0xFFD4AF37)),
];

class AnimatedHomeBackground extends StatefulWidget {
  const AnimatedHomeBackground({super.key, required this.sceneIndex});
  final int sceneIndex;
  @override
  State<AnimatedHomeBackground> createState() => _AnimatedHomeBackgroundState();
}

class _AnimatedHomeBackgroundState extends State<AnimatedHomeBackground>
    with SingleTickerProviderStateMixin {
  // Manual ticker instead of AnimationController.repeat: themed screens
  // mount/unmount this often, and a repeating controller can tick with
  // a negative elapsed in widget tests after the fake clock resets.
  late final Ticker _ticker;
  final _t = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _t.value = (elapsed.inMilliseconds % 14000) / 14000;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_ticker.isActive) _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect reduce-motion (also lets widget tests settle).
    if (MediaQuery.disableAnimationsOf(context)) {
      return HomeScenePreview(sceneIndex: widget.sceneIndex);
    }
    final scene = homeScenes[widget.sceneIndex.clamp(0, homeScenes.length - 1)];
    return RepaintBoundary(
      child: ValueListenableBuilder<double>(
        valueListenable: _t,
        builder: (context, t, child) => CustomPaint(
          painter: HomeScenePainter(scene, t),
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// Static preview for the Settings picker (no 15 running animations).
class HomeScenePreview extends StatelessWidget {
  const HomeScenePreview({super.key, required this.sceneIndex});
  final int sceneIndex;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: HomeScenePainter(
      homeScenes[sceneIndex.clamp(0, homeScenes.length - 1)],
      0.3,
    ),
    size: Size.infinite,
  );
}

class HomeScenePainter extends CustomPainter {
  HomeScenePainter(this.scene, this.t);
  final HomeScene scene;
  final double t; // 0..1 loop

  double _rnd(int seed) {
    final x = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: scene.colors,
        ).createShader(rect),
    );
    final phase = t * math.pi * 2;
    switch (scene.kind) {
      case HomeSceneKind.moonStars:
        _stars(canvas, size, 70);
        _crescent(
          canvas,
          Offset(size.width * .78, size.height * .16),
          size.width * .11,
          const Color(0xFFF2D38A),
        );
      case HomeSceneKind.mosqueNight:
        _stars(canvas, size, 50);
        _crescent(
          canvas,
          Offset(size.width * .82, size.height * .13),
          size.width * .08,
          const Color(0xFFF2D38A),
        );
        _mosque(canvas, size, const Color(0xFF02180F));
      case HomeSceneKind.sunrise:
        _sun(canvas, size, .72 - .1 * (0.5 + 0.5 * math.sin(phase)));
        _hills(canvas, size, const Color(0xFF3B1D2E));
      case HomeSceneKind.sunset:
        _sun(canvas, size, .68 + .06 * (0.5 + 0.5 * math.sin(phase)));
        _hills(canvas, size, const Color(0xFF1B1035));
      case HomeSceneKind.kaabaNight:
        _stars(canvas, size, 80);
        _kaaba(canvas, size);
      case HomeSceneKind.desert:
        _sun(canvas, size, .22);
        _dunes(canvas, size);
      case HomeSceneKind.ocean:
        _crescent(
          canvas,
          Offset(size.width * .18, size.height * .14),
          size.width * .07,
          Colors.white70,
        );
        _waves(canvas, size);
      case HomeSceneKind.rain:
        _clouds(canvas, size, Colors.white24);
        _rain(canvas, size);
      case HomeSceneKind.clouds:
        _sun(canvas, size, .18);
        _clouds(canvas, size, Colors.white70);
      case HomeSceneKind.aurora:
        _stars(canvas, size, 60);
        _aurora(canvas, size, phase);
        _hills(canvas, size, const Color(0xFF02120D));
      case HomeSceneKind.galaxy:
        _stars(canvas, size, 120);
        _galaxy(canvas, size, phase);
      case HomeSceneKind.fireflies:
        _trees(canvas, size, const Color(0xFF02120A));
        _fireflies(canvas, size, phase);
      case HomeSceneKind.mountains:
        _crescent(
          canvas,
          Offset(size.width * .8, size.height * .14),
          size.width * .07,
          Colors.white,
        );
        _mountains(canvas, size);
      case HomeSceneKind.forest:
        _stars(canvas, size, 35);
        _trees(canvas, size, const Color(0xFF031A0E));
        _fireflies(canvas, size, phase, count: 18);
      case HomeSceneKind.geometric:
        _geometric(canvas, size, phase);
        _crescent(
          canvas,
          Offset(size.width * .5, size.height * .2),
          size.width * .09,
          const Color(0xFFC9A227),
        );
    }
  }

  void _stars(Canvas c, Size s, int n) {
    for (var i = 0; i < n; i++) {
      final x = _rnd(i + 1) * s.width;
      final y = _rnd(i + 101) * s.height * .75;
      final tw = .35 + .65 * (0.5 + 0.5 * math.sin(t * 6.28 + i));
      c.drawCircle(
        Offset(x, y),
        .8 + _rnd(i + 201) * 1.6,
        Paint()..color = Colors.white.withValues(alpha: .75 * tw),
      );
    }
  }

  void _crescent(Canvas c, Offset center, double r, Color color) {
    final bob = math.sin(t * 6.28) * 4;
    final ctr = center + Offset(0, bob);
    final evenOdd = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: ctr, radius: r))
      ..addOval(
        Rect.fromCircle(
          center: ctr + Offset(r * .45, -r * .18),
          radius: r * .85,
        ),
      );
    c.drawPath(evenOdd, Paint()..color = color);
  }

  void _sun(Canvas c, Size s, double yFrac) {
    final center = Offset(s.width * .5, s.height * yFrac);
    final r = s.width * .16;
    c.drawCircle(
      center,
      r * 1.7,
      Paint()..color = const Color(0xFFFFD166).withValues(alpha: .25),
    );
    c.drawCircle(center, r, Paint()..color = const Color(0xFFFFD166));
  }

  void _hills(Canvas c, Size s, Color color) {
    final p = Path()..moveTo(0, s.height);
    for (var x = 0.0; x <= s.width; x += 8) {
      final y =
          s.height * .82 + math.sin(x / s.width * 6.28 + 1) * s.height * .03;
      p.lineTo(x, y);
    }
    p.lineTo(s.width, s.height);
    p.close();
    c.drawPath(p, Paint()..color = color.withValues(alpha: .85));
  }

  void _mosque(Canvas c, Size s, Color color) {
    final paint = Paint()..color = color;
    final baseY = s.height * .92;
    final cx = s.width * .5;
    // main block + dome
    c.drawRect(
      Rect.fromLTRB(
        cx - s.width * .3,
        baseY - s.height * .1,
        cx + s.width * .3,
        baseY,
      ),
      paint,
    );
    c.drawArc(
      Rect.fromCenter(
        center: Offset(cx, baseY - s.height * .1),
        width: s.width * .42,
        height: s.height * .24,
      ),
      math.pi,
      math.pi,
      true,
      paint,
    );
    c.drawRect(
      Rect.fromCenter(
        center: Offset(cx, baseY - s.height * .24),
        width: 5,
        height: s.height * .05,
      ),
      paint,
    );
    c.drawCircle(Offset(cx, baseY - s.height * .27), 6, paint);
    // minarets
    for (final dx in [-.38, .38]) {
      final x = cx + s.width * dx;
      c.drawRect(
        Rect.fromLTRB(x - 9, baseY - s.height * .26, x + 9, baseY),
        paint,
      );
      final tri = Path()
        ..moveTo(x - 14, baseY - s.height * .26)
        ..lineTo(x, baseY - s.height * .34)
        ..lineTo(x + 14, baseY - s.height * .26)
        ..close();
      c.drawPath(tri, paint);
    }
    // lit door + windows (soft flicker)
    final flicker = .75 + .25 * math.sin(t * 6.28 * 2);
    final lit = Paint()
      ..color = const Color(0xFFF2D38A).withValues(alpha: flicker);
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromCenter(
          center: Offset(cx, baseY - s.height * .035),
          width: 26,
          height: s.height * .07,
        ),
        topLeft: const Radius.circular(13),
        topRight: const Radius.circular(13),
      ),
      lit,
    );
    for (final dx in [-.18, .18]) {
      c.drawCircle(Offset(cx + s.width * dx, baseY - s.height * .055), 6, lit);
    }
  }

  void _kaaba(Canvas c, Size s) {
    final cx = s.width * .5;
    final baseY = s.height * .9;
    final w = s.width * .52;
    final h = s.height * .3;
    final topY = baseY - h;
    final skew = w * .18;
    // front face
    final front = Path()
      ..moveTo(cx - w / 2, topY + skew * .4)
      ..lineTo(cx + w / 2 - skew, topY)
      ..lineTo(cx + w / 2 - skew, baseY - skew * .4)
      ..lineTo(cx - w / 2, baseY)
      ..close();
    c.drawPath(front, Paint()..color = const Color(0xFF111111));
    // side face
    final side = Path()
      ..moveTo(cx + w / 2 - skew, topY)
      ..lineTo(cx + w / 2, topY + skew * .4)
      ..lineTo(cx + w / 2, baseY)
      ..lineTo(cx + w / 2 - skew, baseY - skew * .4)
      ..close();
    c.drawPath(side, Paint()..color = const Color(0xFF232323));
    // gold band (kiswah) with slow shimmer
    final shimmer = .8 + .2 * math.sin(t * 6.28);
    final band = Paint()
      ..color = const Color(0xFFC9A227).withValues(alpha: shimmer);
    c.drawPath(
      Path()
        ..moveTo(cx - w / 2, topY + skew * .4 + h * .14)
        ..lineTo(cx + w / 2 - skew, topY + h * .14)
        ..lineTo(cx + w / 2 - skew, topY + h * .3)
        ..lineTo(cx - w / 2, topY + skew * .4 + h * .3)
        ..close(),
      band,
    );
    c.drawPath(
      Path()
        ..moveTo(cx + w / 2 - skew, topY + h * .14)
        ..lineTo(cx + w / 2, topY + skew * .4 + h * .14)
        ..lineTo(cx + w / 2, topY + skew * .4 + h * .3)
        ..lineTo(cx + w / 2 - skew, topY + h * .3)
        ..close(),
      band,
    );
    // ground glow
    c.drawOval(
      Rect.fromCenter(
        center: Offset(cx, baseY + 8),
        width: w * 1.5,
        height: 34,
      ),
      Paint()..color = const Color(0xFFC9A227).withValues(alpha: .18),
    );
  }

  void _dunes(Canvas c, Size s) {
    for (var layer = 0; layer < 3; layer++) {
      final drift = math.sin(t * 6.28 + layer) * 10;
      final p = Path()..moveTo(0, s.height);
      for (var x = 0.0; x <= s.width; x += 8) {
        final y =
            s.height * (.62 + layer * .13) +
            math.sin((x + drift) / s.width * 6.28 + layer * 2) *
                s.height *
                .035;
        p.lineTo(x, y);
      }
      p.lineTo(s.width, s.height);
      p.close();
      c.drawPath(
        p,
        Paint()
          ..color = Color.lerp(
            const Color(0xFFE9C46A),
            const Color(0xFF9A6B1F),
            layer / 2,
          )!,
      );
    }
  }

  void _waves(Canvas c, Size s) {
    for (var layer = 0; layer < 4; layer++) {
      final p = Path()..moveTo(0, s.height);
      for (var x = 0.0; x <= s.width; x += 6) {
        final y =
            s.height * (.45 + layer * .14) +
            math.sin(x / 46 + t * 6.28 * (1 + layer * .3) + layer) * 9;
        p.lineTo(x, y);
      }
      p.lineTo(s.width, s.height);
      p.close();
      c.drawPath(
        p,
        Paint()..color = Colors.white.withValues(alpha: .10 + layer * .07),
      );
    }
  }

  void _clouds(Canvas c, Size s, Color color) {
    for (var i = 0; i < 6; i++) {
      final speed = .008 + _rnd(i + 7) * .012;
      final x = ((_rnd(i + 3) + t * speed * 14) % 1.3 - .15) * s.width;
      final y = s.height * (.08 + _rnd(i + 13) * .3);
      final r = s.width * (.09 + _rnd(i + 23) * .07);
      final paint = Paint()..color = color;
      c.drawCircle(Offset(x, y), r, paint);
      c.drawCircle(Offset(x + r * .9, y + r * .15), r * .75, paint);
      c.drawCircle(Offset(x - r * .9, y + r * .18), r * .65, paint);
    }
  }

  void _rain(Canvas c, Size s) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .45)
      ..strokeWidth = 1.6;
    for (var i = 0; i < 70; i++) {
      final x0 = _rnd(i + 31) * s.width;
      final y0 = ((_rnd(i + 41) + t * 1.6) % 1.0) * s.height;
      c.drawLine(Offset(x0, y0), Offset(x0 - 5, y0 + 20), paint);
    }
  }

  void _aurora(Canvas c, Size s, double phase) {
    for (var band = 0; band < 3; band++) {
      final p = Path();
      for (var x = 0.0; x <= s.width; x += 8) {
        final y =
            s.height * (.16 + band * .09) +
            math.sin(x / s.width * 6.28 + phase + band * 1.4) * s.height * .045;
        x == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      for (var x = s.width; x >= 0; x -= 8) {
        final y =
            s.height * (.3 + band * .09) +
            math.sin(x / s.width * 6.28 + phase + band * 1.4) * s.height * .045;
        p.lineTo(x, y);
      }
      p.close();
      c.drawPath(
        p,
        Paint()
          ..color = [
            const Color(0xFF2EE6A8),
            const Color(0xFF35B6C9),
            const Color(0xFF9B5DE5),
          ][band].withValues(alpha: .20),
      );
    }
  }

  void _galaxy(Canvas c, Size s, double phase) {
    final center = Offset(s.width * .5, s.height * .38);
    for (var arm = 0; arm < 2; arm++) {
      for (var i = 0; i < 70; i++) {
        final f = i / 70;
        final angle = arm * math.pi + f * 4.2 + phase * .25;
        final r = f * s.width * .46;
        final pos =
            center + Offset(math.cos(angle) * r, math.sin(angle) * r * .45);
        c.drawCircle(
          pos,
          1 + (1 - f) * 2.2,
          Paint()
            ..color = Color.lerp(
              const Color(0xFFFFD6FF),
              const Color(0xFF7FB6D9),
              f,
            )!.withValues(alpha: .25 + .6 * (1 - f)),
        );
      }
    }
    c.drawCircle(
      center,
      14,
      Paint()..color = Colors.white.withValues(alpha: .85),
    );
  }

  void _fireflies(Canvas c, Size s, double phase, {int count = 34}) {
    for (var i = 0; i < count; i++) {
      final x = (_rnd(i + 51) + .04 * math.sin(phase + i * 1.7)) * s.width;
      final y =
          (.25 + _rnd(i + 61) * .65 + .03 * math.cos(phase * 1.3 + i)) *
          s.height;
      final glow = .35 + .65 * (0.5 + 0.5 * math.sin(phase * 2 + i * 2.3));
      c.drawCircle(
        Offset(x, y),
        5,
        Paint()..color = const Color(0xFFF2D38A).withValues(alpha: .18 * glow),
      );
      c.drawCircle(
        Offset(x, y),
        2,
        Paint()..color = const Color(0xFFFFE9A8).withValues(alpha: glow),
      );
    }
  }

  void _mountains(Canvas c, Size s) {
    for (var layer = 0; layer < 3; layer++) {
      final baseY = s.height * (.68 + layer * .12);
      final p = Path()..moveTo(0, s.height);
      final peaks = 4 + layer;
      for (var i = 0; i <= peaks; i++) {
        final x = s.width * i / peaks;
        final y = baseY - _rnd(layer * 17 + i + 3) * s.height * .22;
        p.lineTo(x, y);
        if (i < peaks) {
          p.lineTo(s.width * (i + .5) / peaks, baseY);
        }
      }
      p.lineTo(s.width, s.height);
      p.close();
      c.drawPath(
        p,
        Paint()
          ..color = Color.lerp(
            const Color(0xFF5E8C7B),
            const Color(0xFF10243E),
            layer / 2,
          )!.withValues(alpha: .9),
      );
    }
  }

  void _trees(Canvas c, Size s, Color color) {
    final paint = Paint()..color = color;
    for (var i = 0; i < 9; i++) {
      final x = s.width * (i + .5) / 9 + (_rnd(i + 71) - .5) * 18;
      final h = s.height * (.22 + _rnd(i + 81) * .18);
      final sway = math.sin(t * 6.28 + i) * 3;
      final baseY = s.height * .98;
      c.drawRect(Rect.fromLTRB(x - 3, baseY - h * .25, x + 3, baseY), paint);
      for (var tier = 0; tier < 3; tier++) {
        final w = s.width * .075 * (1 - tier * .22);
        final yTop = baseY - h + tier * h * .26;
        final tri = Path()
          ..moveTo(x + sway * (tier + 1) / 3, yTop)
          ..lineTo(x - w, yTop + h * .34)
          ..lineTo(x + w, yTop + h * .34)
          ..close();
        c.drawPath(tri, paint);
      }
    }
  }

  void _geometric(Canvas c, Size s, double phase) {
    final paint = Paint()
      ..color = const Color(0xFFC9A227).withValues(alpha: .28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    const step = 64.0;
    final pulse = 1 + .06 * math.sin(phase);
    for (var x = step / 2; x < s.width; x += step) {
      for (var y = step / 2; y < s.height; y += step) {
        final r = step * .34 * pulse;
        // 8-point star: two rotated squares.
        for (final rot in [0.0, math.pi / 4]) {
          final p = Path();
          for (var i = 0; i < 4; i++) {
            final a = rot + i * math.pi / 2;
            final pos = Offset(x + math.cos(a) * r, y + math.sin(a) * r);
            i == 0 ? p.moveTo(pos.dx, pos.dy) : p.lineTo(pos.dx, pos.dy);
          }
          p.close();
          c.drawPath(p, paint);
        }
        c.drawCircle(
          Offset(x, y),
          2.5,
          Paint()..color = const Color(0xFFC9A227).withValues(alpha: .4),
        );
      }
    }
  }

  @override
  bool shouldRepaint(HomeScenePainter old) => old.t != t || old.scene != scene;
}
