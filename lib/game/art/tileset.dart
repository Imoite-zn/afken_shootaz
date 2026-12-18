import 'dart:math';
import 'dart:ui';

import '../../levels/tiles.dart';
import '../../theme/biome.dart';
import '../../theme/palette.dart';

/// Ground, platform and hazard tiles painted procedurally in a biome's colours.
class Tileset {
  Tileset(this.biome) {
    for (var v = 0; v < variants; v++) {
      fill.add(_paint((c) => _soil(c, v, top: false)));
      top.add(_paint((c) => _soil(c, v, top: true)));
    }
    platform = _paint(_platform);
    thorns = _paint(_thorns);
  }

  static const variants = 4;
  static const _s = kTile;

  final Biome biome;
  final List<Image> fill = [];
  final List<Image> top = [];
  late final Image platform;
  late final Image thorns;

  Image _paint(void Function(Canvas c) draw) {
    final recorder = PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_s.toInt(), _s.toInt());
    picture.dispose();
    return image;
  }

  void _soil(Canvas c, int variant, {required bool top}) {
    final rnd = Random(variant * 31 + biome.id.hashCode);
    final p = Paint()..color = biome.soil;
    c.drawRect(const Rect.fromLTWH(0, 0, _s, _s), p);

    // Layered strata
    p.color = biome.soilDark.withValues(alpha: 0.5);
    for (var i = 0; i < 3; i++) {
      final y = 6.0 + i * 10 + rnd.nextDouble() * 3;
      c.drawRect(Rect.fromLTWH(0, y, _s, 1.5), p);
    }
    // Pebbles
    for (var i = 0; i < 6; i++) {
      p.color = (rnd.nextBool() ? biome.speckle : biome.soilDark).withValues(alpha: 0.85);
      final r = 1.2 + rnd.nextDouble() * 2.2;
      c.drawOval(
        Rect.fromCenter(center: Offset(rnd.nextDouble() * _s, rnd.nextDouble() * _s), width: r * 2.2, height: r * 1.5),
        p,
      );
    }
    if (!top) return;

    // Surface band: grass, sand, moss or snow depending on biome.
    p.color = biome.surface;
    c.drawRect(const Rect.fromLTWH(0, 0, _s, 7), p);
    final blades = Path();
    for (var x = 0.0; x < _s; x += 3) {
      final h = 3 + rnd.nextDouble() * 5;
      blades
        ..moveTo(x, 7)
        ..lineTo(x + 1.5, 7 + h * 0.5 + (rnd.nextBool() ? 2 : 0))
        ..lineTo(x + 3, 7);
      if (rnd.nextDouble() < 0.4) {
        blades
          ..moveTo(x, 1)
          ..lineTo(x + 1.5, 1 - h * 0.6)
          ..lineTo(x + 3, 1);
      }
    }
    c.drawPath(blades, p);
    // Highlight line
    p.color = const Color(0xFFFFFFFF).withValues(alpha: 0.18);
    c.drawRect(const Rect.fromLTWH(0, 0, _s, 1.5), p);
  }

  void _platform(Canvas c) {
    final wood = Paint()..color = const Color(0xFF8A5A2B);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 2, _s, 12), const Radius.circular(2)), wood);
    wood.color = const Color(0xFF6A4020);
    c.drawRect(const Rect.fromLTWH(0, 7, _s, 1.2), wood);
    c.drawRect(const Rect.fromLTWH(15, 2, 1.2, 12), wood);
    // Woven rope with beads binding the planks
    final rope = Paint()..color = const Color(0xFFD9B77A);
    c.drawRect(const Rect.fromLTWH(4, 1, 3, 14), rope);
    c.drawRect(const Rect.fromLTWH(25, 1, 3, 14), rope);
    final bead = Paint();
    for (var i = 0; i < 3; i++) {
      bead.color = AfricanColors.beadSequence[i * 2];
      c.drawCircle(Offset(5.5, 15.5 + i * 3.5), 1.6, bead);
      bead.color = AfricanColors.beadSequence[i * 2 + 1];
      c.drawCircle(Offset(26.5, 15.5 + i * 3.5), 1.6, bead);
    }
  }

  void _thorns(Canvas c) {
    final branch = Paint()
      ..color = const Color(0xFF5A3A22)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    c.drawLine(const Offset(0, 28), const Offset(32, 24), branch);
    c.drawLine(const Offset(4, 30), const Offset(28, 18), branch..strokeWidth = 2);
    final spike = Paint()..color = const Color(0xFFF3E6C8);
    for (var i = 0; i < 6; i++) {
      final x = 3.0 + i * 5;
      c.drawPath(
        Path()
          ..moveTo(x - 1.4, 27 - i * 0.6)
          ..lineTo(x + 1, 14 - (i.isEven ? 3 : 0))
          ..lineTo(x + 1.6, 27 - i * 0.6)
          ..close(),
        spike,
      );
    }
  }
}
