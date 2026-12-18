import 'dart:ui';

import 'package:flame/components.dart';

import '../art/sprites.dart';
import 'body.dart';

enum Team { ranger, poacher }

/// Shared behaviour for the player and enemies: sprite animations, facing,
/// health and the white hit flash.
abstract class Character extends Body {
  Character({
    required this.frames,
    required this.maxHealth,
    required this.team,
    required double spriteScale,
    this.tint,
    super.position,
  })  : _spriteScale = spriteScale,
        health = maxHealth,
        super(hitbox: Vector2(18 * spriteScale, 34 * spriteScale), priority: 10);

  final Map<ActorAnim, List<Sprite>> frames;
  final int maxHealth;
  final Team team;
  final double _spriteScale;
  final ColorFilter? tint;

  int health;
  int facing = 1;
  bool get alive => health > 0;

  late final SpriteAnimationGroupComponent<ActorAnim> sprite;
  double _flash = 0;

  @override
  Future<void> onLoad() async {
    sprite = SpriteAnimationGroupComponent<ActorAnim>(
      animations: GameSprites.animations(frames),
      current: ActorAnim.idle,
      size: Vector2(28, 36) * _spriteScale,
      anchor: Anchor.bottomCenter,
      position: Vector2(size.x / 2, size.y),
    );
    sprite.paint.colorFilter = tint;
    add(sprite);
  }

  void setAnim(ActorAnim anim) {
    if (sprite.current != anim) sprite.current = anim;
  }

  void face(int dir) {
    if (dir == 0 || dir == facing) return;
    facing = dir;
    sprite.scale.x = dir.toDouble();
  }

  /// Muzzle position in world space.
  Vector2 get muzzle => Vector2(position.x + facing * size.x * 0.9, position.y - size.y * 0.6);

  /// Returns true if this hit was fatal.
  bool takeDamage(int amount) {
    if (!alive) return false;
    health = (health - amount).clamp(0, maxHealth);
    _flash = 0.08;
    sprite.paint.colorFilter = hitFlash;
    if (health == 0) {
      setAnim(ActorAnim.death);
      onDeath();
      return true;
    }
    return false;
  }

  void onDeath();

  @override
  void update(double dt) {
    super.update(dt);
    if (_flash > 0) {
      _flash -= dt;
      if (_flash <= 0) sprite.paint.colorFilter = tint;
    }
  }
}
