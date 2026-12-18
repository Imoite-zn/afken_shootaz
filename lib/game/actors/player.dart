import 'package:flame/components.dart';

import '../art/sprites.dart';
import '../config.dart';
import '../input.dart';
import 'character.dart';
import 'projectiles.dart';

/// The ranger.
class Player extends Character {
  Player({required super.position, required GameSprites sprites, required this.input})
      : super(
          frames: sprites.player,
          maxHealth: PlayerStats.maxHealth,
          team: Team.ranger,
          spriteScale: 1.2,
        );

  final ControlState input;

  int ammo = PlayerStats.startAmmo;
  int grenades = PlayerStats.startGrenades;

  double _shootTimer = 0;
  double _grenadeTimer = 0;
  double _coyote = 0;
  double _jumpBuffer = 0;
  double _invulnerable = 0;
  double _thornTimer = 0;
  bool _jumpHeld = false;
  double _deadTime = 0;

  bool get invulnerable => _invulnerable > 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (!alive) {
      velocity.x = 0;
      integrate(dt);
      _deadTime += dt;
      if (_deadTime > 1.0) game.onPlayerDied();
      return;
    }

    _shootTimer -= dt;
    _grenadeTimer -= dt;
    _invulnerable -= dt;
    _thornTimer -= dt;

    // Horizontal movement
    final dir = (input.right ? 1 : 0) - (input.left ? 1 : 0);
    final target = dir * Physics.runSpeed;
    final accel = onGround ? 2200.0 : 1300.0;
    if (velocity.x < target) {
      velocity.x = (velocity.x + accel * dt).clamp(-Physics.runSpeed * 2, target);
    } else if (velocity.x > target) {
      velocity.x = (velocity.x - accel * dt).clamp(target, Physics.runSpeed * 2);
    }
    face(dir);

    // Jumping with coyote time, jump buffering and variable height.
    _coyote = onGround ? Physics.coyoteTime : _coyote - dt;
    if (input.jump && !_jumpHeld) _jumpBuffer = Physics.jumpBuffer;
    _jumpBuffer -= dt;
    if (_jumpBuffer > 0 && _coyote > 0) {
      velocity.y = -Physics.jumpSpeed;
      _jumpBuffer = 0;
      _coyote = 0;
      game.effects.dust(position.clone());
    }
    if (!input.jump && velocity.y < -250) velocity.y = -250;
    _jumpHeld = input.jump;

    // Weapons
    if (input.shoot && _shootTimer <= 0) {
      _shootTimer = PlayerStats.shootCooldown;
      if (ammo > 0) {
        ammo--;
        game.world.add(Bullet(
          position: muzzle,
          velocity: Vector2(facing * PlayerStats.bulletSpeed, 0),
          team: team,
          damage: PlayerStats.bulletDamage,
          sprite: game.sprites.bullet,
        ));
        game.effects.muzzleFlash(muzzle, facing);
      } else {
        game.effects.floatingText(centre..y -= 30, 'No ammo!');
        _shootTimer = 0.6;
      }
      game.hudChanged();
    }
    if (input.grenade && _grenadeTimer <= 0 && grenades > 0) {
      _grenadeTimer = PlayerStats.grenadeCooldown;
      grenades--;
      game.world.add(Grenade(
        position: muzzle..y -= 6,
        velocity: Vector2(facing * 300 + velocity.x * 0.5, -430),
        team: team,
        sprite: game.sprites.grenade,
      ));
      game.hudChanged();
    }

    integrate(dt);

    // Hazards
    if (inWater || fellOut) {
      health = 0;
      setAnim(ActorAnim.death);
      onDeath();
      game.effects.splash(position.clone());
      return;
    }
    if (onThorns && _thornTimer <= 0) {
      _thornTimer = 0.5;
      hurt(12, knockUp: true);
    }

    // Animation
    if (!onGround) {
      setAnim(ActorAnim.jump);
    } else if (velocity.x.abs() > 20) {
      setAnim(ActorAnim.run);
    } else {
      setAnim(ActorAnim.idle);
    }
    // Blink while invulnerable.
    sprite.opacity = invulnerable && (_invulnerable * 20).floor().isEven ? 0.4 : 1;
  }

  /// Damage from enemies or hazards, with short invulnerability.
  void hurt(int amount, {int fromDirection = 0, bool knockUp = false}) {
    if (!alive || invulnerable) return;
    takeDamage(amount);
    _invulnerable = PlayerStats.invulnerable;
    if (fromDirection != 0) velocity.x = fromDirection * 220;
    if (knockUp || fromDirection != 0) velocity.y = -300;
    game.shake(4);
    game.hudChanged();
  }

  void heal(int amount) {
    health = (health + amount).clamp(0, maxHealth);
    game.hudChanged();
  }

  @override
  void onDeath() {
    sprite.opacity = 1;
    game.shake(8);
    game.hudChanged();
  }
}
