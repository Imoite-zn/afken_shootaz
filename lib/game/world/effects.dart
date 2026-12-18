import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight, Shadow;

import '../../theme/palette.dart';
import '../afken_game.dart';

class _Particle {
  _Particle(this.pos, this.vel, this.life, this.colour, this.size, this.gravity);

  final Vector2 pos;
  final Vector2 vel;
  double life;
  final Color colour;
  final double size;
  final double gravity;
  late final double start = life;
}

/// One component that owns every short-lived visual effect in the world:
/// sparks, dust, splashes, debris and muzzle flashes.
class Effects extends Component with HasGameReference<AfkenGame> {
  Effects() : super(priority: 50);

  final _particles = <_Particle>[];
  final _rnd = Random();
  final _paint = Paint();

  void _burst(Vector2 at, int count, List<Color> colours,
      {double speed = 120, double life = 0.5, double size = 2.5, double gravity = 600, double up = 0}) {
    for (var i = 0; i < count; i++) {
      final a = _rnd.nextDouble() * pi * 2;
      final s = speed * (0.3 + _rnd.nextDouble() * 0.7);
      _particles.add(_Particle(
        at.clone(),
        Vector2(cos(a) * s, sin(a) * s - up),
        life * (0.6 + _rnd.nextDouble() * 0.6),
        colours[_rnd.nextInt(colours.length)],
        size * (0.6 + _rnd.nextDouble() * 0.8),
        gravity,
      ));
    }
  }

  void sparks(Vector2 at) =>
      _burst(at, 6, const [Color(0xFFFFE082), Color(0xFFFFB300)], speed: 140, life: 0.25, size: 1.8);

  void blood(Vector2 at) => _burst(at, 8, const [Color(0xFFB71C1C), Color(0xFF7F0000)], speed: 110, life: 0.5);

  void dust(Vector2 at) =>
      _burst(at, 6, [AfricanColors.sand.withValues(alpha: 0.8)], speed: 60, life: 0.4, size: 3, gravity: -40);

  void splash(Vector2 at) =>
      _burst(at, 18, const [Color(0xFFB3E5FC), Color(0xFF4FC3F7)], speed: 160, life: 0.7, up: 160);

  void debris(Vector2 at) =>
      _burst(at, 14, const [Color(0xFF8D6E63), Color(0xFFBCAAA4), Color(0xFF5D4037)], speed: 220, life: 0.9, size: 3.5, up: 120);

  void confetti(Vector2 at) =>
      _burst(at, 24, AfricanColors.beadSequence, speed: 180, life: 1.1, size: 3, gravity: 300, up: 150);

  void muzzleFlash(Vector2 at, int facing) {
    _particles.add(_Particle(at.clone(), Vector2(facing * 30, 0), 0.06, const Color(0xFFFFF59D), 7, 0));
    _burst(at, 3, const [Color(0xFFFFCC80)], speed: 80, life: 0.12, size: 1.5, gravity: 0);
  }

  void explosion(Vector2 at) {
    _burst(at, 26, const [Color(0xFFFFB300), Color(0xFFFF7043), Color(0xFF6D4C41), Color(0xFF424242)],
        speed: 260, life: 0.8, size: 4, up: 100);
    game.world.add(SpriteAnimationComponent(
      animation: SpriteAnimation.spriteList(game.sprites.explosion, stepTime: 0.07, loop: false),
      position: at,
      size: Vector2.all(110),
      anchor: Anchor.center,
      priority: 60,
      removeOnFinish: true,
    ));
  }

  void floatingText(Vector2 at, String text, {Color colour = const Color(0xFFFFFFFF), double fontSize = 14}) {
    game.world.add(_FloatingText(text, at, colour, fontSize));
  }

  @override
  void update(double dt) {
    for (final p in _particles) {
      p.life -= dt;
      p.vel.y += p.gravity * dt;
      p.pos.addScaled(p.vel, dt);
    }
    _particles.removeWhere((p) => p.life <= 0);
  }

  @override
  void render(Canvas canvas) {
    for (final p in _particles) {
      final t = (p.life / p.start).clamp(0.0, 1.0);
      _paint.color = p.colour.withValues(alpha: p.colour.a * t);
      canvas.drawRect(Rect.fromCenter(center: p.pos.toOffset(), width: p.size, height: p.size), _paint);
    }
  }
}

class _FloatingText extends TextComponent {
  _FloatingText(String text, Vector2 at, Color colour, double fontSize)
      : super(
          text: text,
          position: at,
          anchor: Anchor.center,
          priority: 70,
          textRenderer: TextPaint(
            style: TextStyle(
              color: colour,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              shadows: const [Shadow(color: Color(0xFF000000), blurRadius: 3, offset: Offset(1, 1))],
            ),
          ),
        );

  double _life = 1.2;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    position.y -= 28 * dt;
    if (_life <= 0) removeFromParent();
  }
}
