import 'dart:math';
import 'dart:ui';

import 'biome.dart';

/// Procedural painters for the parallax layers of each biome.
///
/// Every layer is drawn into a strip [width] wide that tiles seamlessly:
/// shapes near an edge are drawn a second time on the other side.
class SceneryPainter {
  SceneryPainter(this.biome, {this.width = 1024, this.height = 480});

  final Biome biome;
  final double width;
  final double height;

  // ---------------------------------------------------------------- sky

  void paintSky(Canvas canvas, Size size, {double time = 0}) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [biome.skyTop, biome.skyBottom],
        ),
    );

    final rnd = Random(7);
    if (biome.night || biome.skyTop.computeLuminance() < 0.06) {
      final star = Paint();
      for (var i = 0; i < 90; i++) {
        final twinkle = 0.5 + 0.5 * sin(time * 2 + i);
        star.color = const Color(0xFFFFFFFF).withValues(alpha: 0.25 + 0.6 * twinkle * rnd.nextDouble());
        canvas.drawCircle(
          Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height * 0.6),
          rnd.nextDouble() * 1.4 + 0.3,
          star,
        );
      }
    }

    final sunCentre = Offset(size.width * 0.72, size.height * biome.sunY);
    final r = biome.sunRadius * size.height / 480;
    canvas.drawCircle(
      sunCentre,
      r * 2.4,
      Paint()
        ..shader = Gradient.radial(sunCentre, r * 2.4, [
          biome.sunColor.withValues(alpha: 0.45),
          biome.sunColor.withValues(alpha: 0),
        ]),
    );
    canvas.drawCircle(sunCentre, r, Paint()..color = biome.sunColor);
    if (biome.night) {
      // Crescent moon
      canvas.drawCircle(sunCentre + Offset(r * 0.45, -r * 0.2), r * 0.9, Paint()..color = biome.skyTop);
    }
  }

  // ------------------------------------------------------------ horizon

  void paintHorizon(Canvas canvas) {
    final paint = Paint()..color = biome.horizonColor;
    switch (biome.horizon) {
      case Horizon.kilimanjaro:
        _hills(canvas, paint, base: height * 0.72, amp: 14, seed: 3);
        _mountain(canvas, centre: width * 0.4, peakY: height * 0.30, halfWidth: 330, flatTop: 70);
      case Horizon.peaks:
        _mountain(canvas, centre: width * 0.15, peakY: height * 0.26, halfWidth: 260, flatTop: 20);
        _mountain(canvas, centre: width * 0.55, peakY: height * 0.12, halfWidth: 340, flatTop: 60);
        _mountain(canvas, centre: width * 0.9, peakY: height * 0.32, halfWidth: 220, flatTop: 10);
      case Horizon.plains:
        _hills(canvas, paint, base: height * 0.70, amp: 18, seed: 1);
        _giraffes(canvas, Paint()..color = biome.horizonColor.withValues(alpha: 0.9));
      case Horizon.dunes:
        _dunes(canvas, base: height * 0.62, amp: 46, colour: biome.horizonColor, seed: 2);
        _pyramids(canvas, Paint()..color = biome.horizonColor.withValues(alpha: 0.75));
      case Horizon.rainforest:
        _canopy(canvas, paint, base: height * 0.55, bumps: 22, seed: 4);
      case Horizon.cliffs:
        _cliffsAndFalls(canvas);
      case Horizon.camp:
        _hills(canvas, paint, base: height * 0.70, amp: 30, seed: 9);
    }
  }

  // ------------------------------------------------------------ scenery

  void paintScenery(Canvas canvas) {
    final rnd = Random(biome.id.hashCode);
    final paint = Paint()..color = biome.sceneryColor;
    final ground = height * 0.80;
    canvas.drawRect(Rect.fromLTWH(0, ground, width, height - ground), paint);

    switch (biome.scenery) {
      case Scenery.acacia:
        for (var i = 0; i < 4; i++) {
          final x = i * width / 4 + rnd.nextDouble() * 120;
          _wrap(x, 140, (dx) => _acacia(canvas, paint, dx, ground, 0.8 + rnd.nextDouble() * 0.5));
        }
        _wrap(width * 0.62, 120, (dx) => _baobab(canvas, paint, dx, ground, 1.0));
        _wrap(width * 0.15, 80, (dx) => _manyatta(canvas, paint, dx, ground));
      case Scenery.baobab:
        for (var i = 0; i < 3; i++) {
          _wrap(i * width / 3 + 80, 120, (dx) => _baobab(canvas, paint, dx, ground, 0.9 + rnd.nextDouble() * 0.4));
        }
      case Scenery.palms:
        for (var i = 0; i < 3; i++) {
          final x = width * (0.2 + i * 0.12) + rnd.nextDouble() * 30;
          _wrap(x, 80, (dx) => _palm(canvas, paint, dx, ground, 0.8 + rnd.nextDouble() * 0.4));
        }
        _wrap(width * 0.78, 90, (dx) => _camel(canvas, paint, dx, ground));
      case Scenery.jungle:
        for (var i = 0; i < 9; i++) {
          final x = i * width / 9 + rnd.nextDouble() * 40;
          _wrap(x, 120, (dx) => _jungleTree(canvas, paint, dx, ground, 0.8 + rnd.nextDouble() * 0.6));
        }
      case Scenery.reeds:
        for (var x = 0.0; x < width; x += 9 + rnd.nextDouble() * 10) {
          final h = 30 + rnd.nextDouble() * 50;
          canvas.drawRect(Rect.fromLTWH(x, ground - h, 2.5, h), paint);
          canvas.drawOval(Rect.fromLTWH(x - 1.5, ground - h - 10, 5.5, 14), paint);
        }
        _wrap(width * 0.4, 120, (dx) => _acacia(canvas, paint, dx, ground, 1.1));
        _wrap(width * 0.8, 120, (dx) => _baobab(canvas, paint, dx, ground, 0.8));
      case Scenery.pines:
        for (var i = 0; i < 14; i++) {
          final x = i * width / 14 + rnd.nextDouble() * 30;
          _wrap(x, 40, (dx) => _lobelia(canvas, paint, dx, ground, 0.7 + rnd.nextDouble() * 0.6));
        }
      case Scenery.tents:
        for (var i = 0; i < 4; i++) {
          final x = i * width / 4 + 60 + rnd.nextDouble() * 60;
          _wrap(x, 90, (dx) => _tent(canvas, paint, dx, ground));
        }
        _wrap(width * 0.5, 60, (dx) => _watchtower(canvas, paint, dx, ground));
    }
  }

  // --------------------------------------------------------------- near

  void paintNear(Canvas canvas) {
    final rnd = Random(biome.id.hashCode ^ 0x5a5a);
    final paint = Paint()..color = biome.nearColor;
    final ground = height * 0.93;
    canvas.drawRect(Rect.fromLTWH(0, ground, width, height - ground), paint);
    for (var x = 0.0; x < width; x += 6 + rnd.nextDouble() * 14) {
      final h = 8 + rnd.nextDouble() * 26;
      final lean = (rnd.nextDouble() - 0.5) * 10;
      canvas.drawPath(
        Path()
          ..moveTo(x - 3, ground + 1)
          ..lineTo(x + lean, ground - h)
          ..lineTo(x + 3, ground + 1)
          ..close(),
        paint,
      );
    }
  }

  // ============================================================ helpers

  void _wrap(double x, double halfWidth, void Function(double dx) draw) {
    draw(x);
    if (x - halfWidth < 0) draw(x + width);
    if (x + halfWidth > width) draw(x - width);
  }

  void _hills(Canvas canvas, Paint paint, {required double base, required double amp, required int seed}) {
    final rnd = Random(seed);
    final waves = [1 + rnd.nextInt(2), 3 + rnd.nextInt(2), 6];
    final phases = [rnd.nextDouble() * 6, rnd.nextDouble() * 6, rnd.nextDouble() * 6];
    final path = Path()..moveTo(0, height);
    for (var x = 0.0; x <= width; x += 8) {
      var y = base;
      for (var i = 0; i < waves.length; i++) {
        y -= amp / (i + 1) * sin(x / width * 2 * pi * waves[i] + phases[i]);
      }
      path.lineTo(x, y);
    }
    path
      ..lineTo(width, height)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _mountain(Canvas canvas, {required double centre, required double peakY, required double halfWidth, required double flatTop}) {
    final base = height * 0.78;
    final body = Path()
      ..moveTo(centre - halfWidth, base)
      ..lineTo(centre - flatTop / 2, peakY)
      ..quadraticBezierTo(centre, peakY - 6, centre + flatTop / 2, peakY)
      ..lineTo(centre + halfWidth, base)
      ..close();
    _wrap(centre, halfWidth, (dx) {
      canvas.drawPath(body.shift(Offset(dx - centre, 0)), Paint()..color = biome.horizonColor);
    });
    final accent = biome.horizonAccent;
    if (accent == null) return;
    // Snow cap with jagged lower edge.
    final capDepth = (base - peakY) * 0.28;
    final slope = (halfWidth - flatTop / 2) / (base - peakY);
    final leftX = centre - flatTop / 2 - capDepth * slope;
    final rightX = centre + flatTop / 2 + capDepth * slope;
    final cap = Path()
      ..moveTo(centre - flatTop / 2, peakY)
      ..quadraticBezierTo(centre, peakY - 6, centre + flatTop / 2, peakY)
      ..lineTo(rightX, peakY + capDepth);
    const teeth = 7;
    for (var i = 1; i <= teeth; i++) {
      final x = rightX - (rightX - leftX) * i / teeth;
      final y = peakY + capDepth - (i.isOdd ? capDepth * 0.35 : 0);
      cap.lineTo(x, y);
    }
    cap.close();
    _wrap(centre, halfWidth, (dx) {
      canvas.drawPath(cap.shift(Offset(dx - centre, 0)), Paint()..color = accent);
    });
  }

  void _dunes(Canvas canvas, {required double base, required double amp, required Color colour, required int seed}) {
    _hills(canvas, Paint()..color = colour, base: base, amp: amp, seed: seed);
    final accent = biome.horizonAccent;
    if (accent != null) {
      _hills(canvas, Paint()..color = accent, base: base + 40, amp: amp * 0.7, seed: seed + 5);
    }
  }

  void _pyramids(Canvas canvas, Paint paint) {
    for (final p in [(0.2, 90.0), (0.28, 60.0)]) {
      final cx = width * p.$1;
      final h = p.$2;
      final base = height * 0.6;
      canvas.drawPath(
        Path()
          ..moveTo(cx - h, base)
          ..lineTo(cx, base - h)
          ..lineTo(cx + h, base)
          ..close(),
        paint,
      );
    }
  }

  void _canopy(Canvas canvas, Paint paint, {required double base, required int bumps, required int seed}) {
    final rnd = Random(seed);
    canvas.drawRect(Rect.fromLTWH(0, base, width, height - base), paint);
    final step = width / bumps;
    for (var i = 0; i < bumps; i++) {
      final r = step * (0.6 + rnd.nextDouble() * 0.5);
      canvas.drawCircle(Offset(i * step + step / 2, base - rnd.nextDouble() * 30), r, paint);
    }
    canvas.drawCircle(Offset(step / 2 + width, base), step * 0.8, paint);
  }

  void _cliffsAndFalls(Canvas canvas) {
    final cliff = Paint()..color = biome.horizonColor;
    final top = height * 0.38;
    canvas.drawRect(Rect.fromLTWH(0, top, width, height - top), cliff);
    final rnd = Random(11);
    for (var i = 0; i < 6; i++) {
      final x = i * width / 6 + rnd.nextDouble() * 60;
      final w = 40 + rnd.nextDouble() * 70;
      canvas.drawRect(
        Rect.fromLTWH(x, top, w, height - top),
        Paint()..color = biome.water.withValues(alpha: 0.85),
      );
      // Streaks
      final streak = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.35);
      for (var s = 0; s < 5; s++) {
        canvas.drawRect(Rect.fromLTWH(x + rnd.nextDouble() * w, top, 2, height - top), streak);
      }
    }
    // Spray cloud ("the smoke that thunders")
    final mist = Paint()..color = (biome.horizonAccent ?? const Color(0xFFFFFFFF)).withValues(alpha: 0.55);
    for (var x = 0.0; x < width + 60; x += 50) {
      canvas.drawCircle(Offset(x, height * 0.66 + rnd.nextDouble() * 20), 40 + rnd.nextDouble() * 20, mist);
    }
  }

  void _giraffes(Canvas canvas, Paint paint) {
    for (final g in [(0.18, 1.0), (0.24, 0.8), (0.82, 0.9)]) {
      final x = width * g.$1;
      final s = g.$2;
      final base = height * 0.70;
      // legs
      for (final lx in [-14.0, -8.0, 8.0, 14.0]) {
        canvas.drawRect(Rect.fromLTWH(x + lx * s, base - 30 * s, 2.5 * s, 30 * s), paint);
      }
      // body
      canvas.drawOval(Rect.fromLTWH(x - 17 * s, base - 42 * s, 34 * s, 16 * s), paint);
      // neck
      canvas.drawPath(
        Path()
          ..moveTo(x + 10 * s, base - 38 * s)
          ..lineTo(x + 22 * s, base - 80 * s)
          ..lineTo(x + 27 * s, base - 78 * s)
          ..lineTo(x + 17 * s, base - 34 * s)
          ..close(),
        paint,
      );
      // head
      canvas.drawOval(Rect.fromLTWH(x + 20 * s, base - 86 * s, 14 * s, 7 * s), paint);
    }
  }

  void _acacia(Canvas canvas, Paint paint, double x, double ground, double s) {
    final trunk = Path()
      ..moveTo(x - 4 * s, ground)
      ..lineTo(x - 2 * s, ground - 60 * s)
      ..lineTo(x - 26 * s, ground - 92 * s)
      ..lineTo(x - 22 * s, ground - 94 * s)
      ..lineTo(x + 1 * s, ground - 68 * s)
      ..lineTo(x + 24 * s, ground - 96 * s)
      ..lineTo(x + 28 * s, ground - 94 * s)
      ..lineTo(x + 5 * s, ground - 60 * s)
      ..lineTo(x + 4 * s, ground)
      ..close();
    canvas.drawPath(trunk, paint);
    // Flat umbrella crown
    canvas.drawOval(Rect.fromCenter(center: Offset(x, ground - 104 * s), width: 150 * s, height: 26 * s), paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(x - 30 * s, ground - 110 * s), width: 70 * s, height: 18 * s), paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(x + 34 * s, ground - 108 * s), width: 70 * s, height: 16 * s), paint);
  }

  void _baobab(Canvas canvas, Paint paint, double x, double ground, double s) {
    final trunk = Path()
      ..moveTo(x - 28 * s, ground)
      ..quadraticBezierTo(x - 34 * s, ground - 60 * s, x - 18 * s, ground - 110 * s)
      ..lineTo(x + 18 * s, ground - 110 * s)
      ..quadraticBezierTo(x + 34 * s, ground - 60 * s, x + 28 * s, ground)
      ..close();
    canvas.drawPath(trunk, paint);
    final branch = Paint()
      ..color = paint.color
      ..strokeWidth = 5 * s
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final b in [(-40.0, -140.0), (-20.0, -150.0), (0.0, -146.0), (22.0, -152.0), (42.0, -138.0)]) {
      canvas.drawLine(Offset(x + b.$1 * 0.3 * s, ground - 108 * s), Offset(x + b.$1 * s, ground + b.$2 * s), branch);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + b.$1 * s, ground + (b.$2 - 2) * s), width: 30 * s, height: 9 * s),
        paint,
      );
    }
  }

  void _manyatta(Canvas canvas, Paint paint, double x, double ground) {
    for (final h in [(-30.0, 1.0), (10.0, 0.8), (42.0, 0.9)]) {
      final cx = x + h.$1;
      final s = h.$2;
      canvas.drawPath(
        Path()
          ..moveTo(cx - 20 * s, ground)
          ..quadraticBezierTo(cx - 20 * s, ground - 28 * s, cx, ground - 28 * s)
          ..quadraticBezierTo(cx + 20 * s, ground - 28 * s, cx + 20 * s, ground)
          ..close(),
        paint,
      );
    }
  }

  void _palm(Canvas canvas, Paint paint, double x, double ground, double s) {
    final trunk = Path()
      ..moveTo(x - 3 * s, ground)
      ..quadraticBezierTo(x + 12 * s, ground - 50 * s, x + 6 * s, ground - 100 * s)
      ..lineTo(x + 10 * s, ground - 100 * s)
      ..quadraticBezierTo(x + 17 * s, ground - 50 * s, x + 4 * s, ground)
      ..close();
    canvas.drawPath(trunk, paint);
    final top = Offset(x + 8 * s, ground - 100 * s);
    for (var i = 0; i < 7; i++) {
      final a = -pi + i * pi / 6;
      final end = top + Offset(cos(a) * 44 * s, sin(a) * 18 * s + 16 * s);
      final ctrl = top + Offset(cos(a) * 22 * s, -14 * s);
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy + 8 * s, top.dx, top.dy + 4 * s)
          ..close(),
        paint,
      );
    }
  }

  void _camel(Canvas canvas, Paint paint, double x, double ground) {
    for (final lx in [-16.0, -10.0, 10.0, 16.0]) {
      canvas.drawRect(Rect.fromLTWH(x + lx, ground - 28, 3, 28), paint);
    }
    canvas.drawOval(Rect.fromLTWH(x - 20, ground - 40, 42, 16), paint);
    canvas.drawCircle(Offset(x - 4, ground - 42), 9, paint);
    canvas.drawPath(
      Path()
        ..moveTo(x + 18, ground - 34)
        ..lineTo(x + 30, ground - 56)
        ..lineTo(x + 40, ground - 54)
        ..lineTo(x + 34, ground - 50)
        ..lineTo(x + 24, ground - 30)
        ..close(),
      paint,
    );
  }

  void _jungleTree(Canvas canvas, Paint paint, double x, double ground, double s) {
    canvas.drawRect(Rect.fromLTWH(x - 5 * s, ground - 150 * s, 10 * s, 150 * s), paint);
    for (final c in [(-30.0, -150.0, 40.0), (25.0, -160.0, 44.0), (0.0, -185.0, 48.0), (-10.0, -125.0, 30.0)]) {
      canvas.drawCircle(Offset(x + c.$1 * s, ground + c.$2 * s), c.$3 * s, paint);
    }
    // Hanging vines
    final vine = Paint()
      ..color = paint.color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final v in [-36.0, -12.0, 20.0, 38.0]) {
      canvas.drawLine(Offset(x + v * s, ground - 140 * s), Offset(x + v * s + 3, ground - 70 * s), vine);
    }
  }

  void _lobelia(Canvas canvas, Paint paint, double x, double ground, double s) {
    // Giant lobelia / groundsel silhouettes of Kilimanjaro's alpine zone.
    canvas.drawRect(Rect.fromLTWH(x - 3 * s, ground - 50 * s, 6 * s, 50 * s), paint);
    canvas.drawPath(
      Path()
        ..moveTo(x - 10 * s, ground - 40 * s)
        ..quadraticBezierTo(x - 12 * s, ground - 100 * s, x, ground - 110 * s)
        ..quadraticBezierTo(x + 12 * s, ground - 100 * s, x + 10 * s, ground - 40 * s)
        ..close(),
      paint,
    );
    canvas.drawCircle(Offset(x, ground - 44 * s), 16 * s, paint);
  }

  void _tent(Canvas canvas, Paint paint, double x, double ground) {
    canvas.drawPath(
      Path()
        ..moveTo(x - 46, ground)
        ..lineTo(x - 30, ground - 46)
        ..lineTo(x + 30, ground - 46)
        ..lineTo(x + 46, ground)
        ..close(),
      paint,
    );
    // Lit doorway
    canvas.drawPath(
      Path()
        ..moveTo(x - 9, ground)
        ..lineTo(x, ground - 26)
        ..lineTo(x + 9, ground)
        ..close(),
      Paint()..color = const Color(0xFFFF9B3D).withValues(alpha: 0.8),
    );
  }

  void _watchtower(Canvas canvas, Paint paint, double x, double ground) {
    final post = Paint()
      ..color = paint.color
      ..strokeWidth = 4;
    canvas.drawLine(Offset(x - 18, ground), Offset(x - 12, ground - 110), post);
    canvas.drawLine(Offset(x + 18, ground), Offset(x + 12, ground - 110), post);
    canvas.drawLine(Offset(x - 16, ground - 40), Offset(x + 16, ground - 80), post..strokeWidth = 2);
    canvas.drawRect(Rect.fromLTWH(x - 22, ground - 130, 44, 22), paint);
    canvas.drawPath(
      Path()
        ..moveTo(x - 28, ground - 130)
        ..lineTo(x, ground - 150)
        ..lineTo(x + 28, ground - 130)
        ..close(),
      paint,
    );
    // Searchlight cone
    canvas.drawPath(
      Path()
        ..moveTo(x + 10, ground - 120)
        ..lineTo(x + 140, ground - 20)
        ..lineTo(x + 70, ground - 10)
        ..close(),
      Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: 0.12),
    );
  }
}
