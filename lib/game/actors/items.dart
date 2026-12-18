import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../levels/level_data.dart';
import '../../levels/tiles.dart';
import '../../theme/palette.dart';
import '../afken_game.dart';

/// Ammo, grenade and health crates that bob gently until collected.
class Pickup extends SpriteComponent with HasGameReference<AfkenGame> {
  Pickup({required this.kind, required Vector2 position, required Sprite sprite})
      : _baseY = position.y,
        super(sprite: sprite, position: position, size: Vector2.all(26), anchor: Anchor.center, priority: 5);

  final PickupKind kind;
  final double _baseY;
  double _t = Random().nextDouble() * 6;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    position.y = _baseY + sin(_t * 3) * 3;
    final player = game.player;
    if (player.alive && player.hitRect.overlaps(toRect())) {
      game.collect(this);
      removeFromParent();
    }
  }
}

/// Animals the poachers have caged. Touch the cage to free them.
enum Animal { elephant, rhino, pangolin, lionCub, gorilla }

class Cage extends PositionComponent with HasGameReference<AfkenGame> {
  Cage({required Vector2 position, required this.animal})
      : super(position: position, size: Vector2(44, 40), anchor: Anchor.bottomCenter, priority: 4);

  final Animal animal;
  bool open = false;
  double _t = 0;
  double _runOff = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (open) {
      _runOff += dt;
      if (_runOff > 2.5) removeFromParent();
      return;
    }
    final player = game.player;
    if (player.alive && player.hitRect.overlaps(toRect())) {
      open = true;
      game.rescue(this);
    }
  }

  @override
  void render(Canvas canvas) {
    final w = size.x, h = size.y;
    // Animal (runs away once freed)
    canvas.save();
    final shiver = open ? 0.0 : sin(_t * 18) * 0.6;
    final escape = open ? _runOff * 120 : 0.0;
    final opacity = open ? (1 - _runOff / 2.5).clamp(0.0, 1.0) : 1.0;
    canvas.translate(w / 2 + shiver + escape, h - 3 - (open ? (sin(_runOff * 14).abs() * 6) : 0));
    _AnimalPainter.paint(canvas, animal, opacity);
    canvas.restore();
    if (open) return;

    // Wooden cage with rope ties
    final bar = Paint()..color = const Color(0xFF6B4423);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, 4), bar);
    canvas.drawRect(Rect.fromLTWH(0, h - 4, w, 4), bar);
    for (var i = 0; i <= 5; i++) {
      canvas.drawRect(Rect.fromLTWH(i * (w - 3) / 5, 0, 3, h), bar);
    }
    final rope = Paint()..color = AfricanColors.sand;
    canvas.drawRect(Rect.fromLTWH(-1, 4, 5, 3), rope);
    canvas.drawRect(Rect.fromLTWH(w - 4, 4, 5, 3), rope);
    // "Help" pulse
    final pulse = (sin(_t * 4) + 1) / 2;
    canvas.drawCircle(
      Offset(w / 2, -10 - pulse * 3),
      5,
      Paint()..color = AfricanColors.kenteGold.withValues(alpha: 0.5 + pulse * 0.5),
    );
    canvas.drawRect(Rect.fromLTWH(w / 2 - 1, -14 - pulse * 3, 2, 5), Paint()..color = AfricanColors.kenteBlack);
  }
}

/// Simple silhouettes for the rescued animals, drawn around (0,0) at the feet.
class _AnimalPainter {
  static void paint(Canvas c, Animal a, double opacity) {
    final body = Paint()..color = _colour(a).withValues(alpha: opacity);
    final dark = Paint()..color = const Color(0xFF1B1B1B).withValues(alpha: opacity);
    switch (a) {
      case Animal.elephant:
        c.drawOval(const Rect.fromLTWH(-14, -24, 26, 18), body);
        for (final x in [-12.0, -6.0, 3.0, 8.0]) {
          c.drawRect(Rect.fromLTWH(x, -10, 4, 10), body);
        }
        c.drawCircle(const Offset(12, -20), 7, body);
        c.drawOval(const Rect.fromLTWH(4, -27, 9, 12), Paint()..color = _shade(a).withValues(alpha: opacity));
        c.drawRect(const Rect.fromLTWH(16, -18, 3, 14), body);
        c.drawCircle(const Offset(14, -22), 1.2, dark);
      case Animal.rhino:
        c.drawOval(const Rect.fromLTWH(-16, -22, 28, 16), body);
        for (final x in [-13.0, -7.0, 3.0, 8.0]) {
          c.drawRect(Rect.fromLTWH(x, -9, 4, 9), body);
        }
        c.drawOval(const Rect.fromLTWH(8, -20, 12, 10), body);
        c.drawPath(
          Path()
            ..moveTo(17, -18)
            ..lineTo(22, -27)
            ..lineTo(20, -16)
            ..close(),
          Paint()..color = AfricanColors.ivoryCream.withValues(alpha: opacity),
        );
        c.drawCircle(const Offset(14, -17), 1.2, dark);
      case Animal.pangolin:
        for (var i = 0; i < 5; i++) {
          c.drawOval(Rect.fromLTWH(-14 + i * 5.0, -14 + (i - 2).abs() * 1.5, 9, 10), i.isEven ? body : Paint()..color = _shade(a).withValues(alpha: opacity));
        }
        c.drawOval(const Rect.fromLTWH(10, -9, 9, 6), body);
        c.drawCircle(const Offset(16, -7), 1, dark);
      case Animal.lionCub:
        c.drawOval(const Rect.fromLTWH(-12, -16, 20, 11), body);
        for (final x in [-10.0, -5.0, 2.0, 6.0]) {
          c.drawRect(Rect.fromLTWH(x, -7, 3, 7), body);
        }
        c.drawCircle(const Offset(10, -16), 7, body);
        c.drawCircle(const Offset(7, -22), 2.5, body);
        c.drawCircle(const Offset(13, -22), 2.5, body);
        c.drawCircle(const Offset(12, -16), 1.2, dark);
        c.drawLine(const Offset(-12, -12), const Offset(-17, -18), body..strokeWidth = 2);
      case Animal.gorilla:
        c.drawOval(const Rect.fromLTWH(-10, -28, 20, 22), body);
        c.drawCircle(const Offset(0, -30), 7, body);
        c.drawRect(const Rect.fromLTWH(-14, -22, 5, 20), body);
        c.drawRect(const Rect.fromLTWH(9, -22, 5, 20), body);
        c.drawRect(const Rect.fromLTWH(-7, -8, 5, 8), body);
        c.drawRect(const Rect.fromLTWH(2, -8, 5, 8), body);
        c.drawOval(const Rect.fromLTWH(-4, -31, 8, 6), Paint()..color = _shade(a).withValues(alpha: opacity));
    }
  }

  static Color _colour(Animal a) => switch (a) {
        Animal.elephant => const Color(0xFF8D8A8F),
        Animal.rhino => const Color(0xFF7E7569),
        Animal.pangolin => const Color(0xFF9C6B3C),
        Animal.lionCub => const Color(0xFFD9A24A),
        Animal.gorilla => const Color(0xFF2F2A2A),
      };

  static Color _shade(Animal a) => switch (a) {
        Animal.elephant => const Color(0xFF6E6A70),
        Animal.rhino => const Color(0xFF5E564C),
        Animal.pangolin => const Color(0xFF7A4F28),
        Animal.lionCub => const Color(0xFFB07E30),
        Animal.gorilla => const Color(0xFF5A5050),
      };
}

/// The ranger post at the end of the level.
class ExitPost extends SpriteComponent with HasGameReference<AfkenGame> {
  ExitPost({required Vector2 position, required Sprite sprite})
      : super(sprite: sprite, position: position, size: Vector2.all(kTile * 1.4), anchor: Anchor.bottomCenter, priority: 3);

  double _cooldown = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _cooldown -= dt;
    final player = game.player;
    if (!player.alive || !player.hitRect.overlaps(toRect())) return;
    if (game.bossAlive) {
      if (_cooldown <= 0) {
        game.effects.floatingText(position.clone()..y -= 60, 'Defeat the warlord!');
        _cooldown = 2;
      }
      return;
    }
    game.completeLevel();
  }
}
