import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../levels/tiles.dart';
import '../afken_game.dart';
import 'body.dart';
import 'character.dart';

/// A bullet flying in a straight line until it hits a wall or a character.
class Bullet extends SpriteComponent with HasGameReference<AfkenGame> {
  Bullet({
    required Vector2 position,
    required this.velocity,
    required this.team,
    required this.damage,
    required Sprite sprite,
  }) : super(
          sprite: sprite,
          position: position,
          size: Vector2.all(team == Team.ranger ? 9 : 8),
          anchor: Anchor.center,
          priority: 20,
        ) {
    if (team == Team.poacher) paint.colorFilter = const ColorFilter.mode(Color(0xFFFF7043), BlendMode.modulate);
  }

  final Vector2 velocity;
  final Team team;
  final int damage;
  double _life = 2.5;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    position.addScaled(velocity, dt);
    if (_life <= 0) {
      removeFromParent();
      return;
    }

    final col = (position.x / kTile).floor();
    final row = (position.y / kTile).floor();
    if (game.level.isSolid(col, row)) {
      if (game.level.at(col, row) == T.crate) game.damageCrate(col, row, 1);
      game.effects.sparks(position.clone());
      removeFromParent();
      return;
    }

    final targets = team == Team.ranger ? game.enemies : [game.player];
    for (final target in targets) {
      if (!target.alive) continue;
      if (target.hitRect.contains(position.toOffset())) {
        game.onBulletHit(target, this);
        removeFromParent();
        return;
      }
    }
  }
}

/// A grenade that bounces, then explodes when its fuse runs out.
class Grenade extends Body {
  Grenade({
    required Vector2 position,
    required Vector2 velocity,
    required this.team,
    required Sprite sprite,
    this.fuse = 1.5,
  })  : _sprite = sprite,
        super(hitbox: Vector2(10, 12), position: position, priority: 15) {
    this.velocity.setFrom(velocity);
  }

  final Team team;
  final Sprite _sprite;
  double fuse;
  late final SpriteComponent _view;

  @override
  Future<void> onLoad() async {
    add(_view = SpriteComponent(sprite: _sprite, size: Vector2(12, 14), anchor: Anchor.center, position: size / 2));
  }

  @override
  void update(double dt) {
    super.update(dt);
    final before = velocity.clone();
    integrate(dt);
    if (hitWallX) velocity.x = -before.x * 0.5;
    if (onGround) {
      velocity.x *= pow(0.02, dt).toDouble();
      if (before.y > 120) velocity.y = -before.y * 0.35;
    }
    _view.angle += velocity.x * dt * 0.05;

    fuse -= dt;
    if (fuse <= 0 || inWater || fellOut) {
      removeFromParent();
      if (!fellOut) game.explode(centre, team);
    }
  }
}
