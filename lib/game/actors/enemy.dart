import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../levels/level_def.dart';
import '../../levels/tiles.dart';
import '../art/sprites.dart';
import '../config.dart';
import 'character.dart';
import 'projectiles.dart';

enum _Mode { patrol, rest, engage }

/// A poacher. Behaviour depends on [kind]:
/// * poacher – patrols, stops and shoots when it sees you;
/// * sniper  – stays put, paints you with a laser, then fires a heavy round;
/// * brute   – charges you down and fires shotgun bursts;
/// * warlord – the boss: hunts, jumps, fires bursts and throws grenades.
class Enemy extends Character {
  Enemy({
    required this.kind,
    required super.position,
    required GameSprites sprites,
    required double healthScale,
    required this.accuracy,
    required int seed,
  })  : config = EnemyConfig.byKind[kind]!,
        _rnd = Random(seed),
        super(
          frames: sprites.enemy,
          maxHealth: (EnemyConfig.byKind[kind]!.health * healthScale).round(),
          team: Team.poacher,
          spriteScale: EnemyConfig.byKind[kind]!.scale,
          tint: tintFilter(EnemyConfig.byKind[kind]!.tint),
        );

  final EnemyKind kind;
  final EnemyConfig config;
  final double accuracy;
  final Random _rnd;

  _Mode _mode = _Mode.patrol;
  double _modeTimer = 2;
  double _fireTimer = 1;
  double _burstLeft = 0;
  double _burstTimer = 0;
  double _aim = 0;
  double _alert = 0;
  double _grenadeTimer = 3;
  double _contactTimer = 0;
  double _deadTime = 0;

  bool get isBoss => kind == EnemyKind.warlord;
  bool get enraged => isBoss && health < maxHealth / 2;

  /// 0..1 progress of a sniper's aim, for drawing the laser.
  double get aimProgress => config.aimTime == 0 ? 0 : (_aim / config.aimTime).clamp(0, 1);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    face(_rnd.nextBool() ? 1 : -1);
    _fireTimer = 0.5 + _rnd.nextDouble();
    add(_EnemyOverlay(this));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!alive) {
      velocity.x = 0;
      integrate(dt);
      _deadTime += dt;
      if (_deadTime > 1.6) {
        sprite.opacity = (1 - (_deadTime - 1.6) / 0.6).clamp(0, 1);
        if (_deadTime > 2.2) removeFromParent();
      }
      return;
    }

    _fireTimer -= dt;
    _alert -= dt;
    _contactTimer -= dt;
    _modeTimer -= dt;

    final player = game.player;
    final sees = player.alive && _canSee();
    if (sees) {
      _mode = _Mode.engage;
      _alert = isBoss ? 999 : 2.5;
    } else if (_mode == _Mode.engage && _alert <= 0) {
      _mode = _Mode.patrol;
      _modeTimer = 2 + _rnd.nextDouble() * 2;
      _aim = 0;
    }

    switch (_mode) {
      case _Mode.engage:
        _engage(dt, sees);
      case _Mode.patrol:
        _patrol();
      case _Mode.rest:
        velocity.x = 0;
        if (_modeTimer <= 0) {
          _mode = _Mode.patrol;
          _modeTimer = 2 + _rnd.nextDouble() * 3;
          if (_rnd.nextBool() || config.stationary) face(-facing);
        }
    }

    _updateBurst(dt);
    integrate(dt);

    if (inWater || fellOut) {
      takeDamage(health);
      game.onEnemyKilled(this, silent: true);
      return;
    }

    // Contact damage from brutes and the boss.
    if (config.contactDamage > 0 && _contactTimer <= 0 && player.alive && hitRect.overlaps(player.hitRect)) {
      _contactTimer = 0.8;
      player.hurt(config.contactDamage, fromDirection: player.position.x > position.x ? 1 : -1);
    }

    if (!onGround) {
      setAnim(ActorAnim.jump);
    } else if (velocity.x.abs() > 5) {
      setAnim(ActorAnim.run);
    } else {
      setAnim(ActorAnim.idle);
    }
  }

  void _patrol() {
    if (config.stationary) {
      velocity.x = 0;
      if (_modeTimer <= 0) {
        _mode = _Mode.rest;
        _modeTimer = 1.5 + _rnd.nextDouble() * 2;
      }
      return;
    }
    if (wallAhead(facing) || !groundAhead(facing)) face(-facing);
    velocity.x = facing * config.patrolSpeed;
    if (_modeTimer <= 0) {
      _mode = _Mode.rest;
      _modeTimer = 0.8 + _rnd.nextDouble() * 1.5;
    }
  }

  void _engage(double dt, bool sees) {
    final player = game.player;
    final dx = player.position.x - position.x;
    final dir = dx.sign.toInt();
    face(dir);

    final speedBoost = enraged ? 1.35 : 1.0;
    if (config.chargeSpeed > 0) {
      final keepAway = isBoss ? 4 * kTile : 0.0;
      var move = dx.abs() > keepAway + 8 ? dir : (isBoss && dx.abs() < keepAway - 40 ? -dir : 0);
      if (move != 0 && (!groundAhead(move) || wallAhead(move))) {
        // Hop up a step, otherwise hold the ledge.
        if (wallAhead(move) && onGround && isBoss) {
          velocity.y = -Physics.jumpSpeed * 0.9;
        } else if (!groundAhead(move)) {
          move = 0;
        }
      }
      velocity.x = move * config.chargeSpeed * speedBoost;
      if (isBoss && onGround && _rnd.nextDouble() < dt * 0.4) velocity.y = -Physics.jumpSpeed * 0.85;
    } else {
      velocity.x = 0;
    }

    if (isBoss) {
      _grenadeTimer -= dt * speedBoost;
      if (_grenadeTimer <= 0) {
        _grenadeTimer = config.grenadeEvery;
        final flight = (dx.abs() / 300).clamp(0.4, 1.4);
        game.world.add(Grenade(
          position: muzzle..y -= 10,
          velocity: Vector2(dx / flight * 0.55, -420),
          team: team,
          sprite: game.sprites.grenade,
          fuse: 1.6,
        ));
      }
    }

    if (!sees) {
      _aim = 0;
      return;
    }

    if (config.aimTime > 0) {
      _aim += dt;
      if (_aim >= config.aimTime && _fireTimer <= 0) {
        _fire(spread: 0.02);
        _aim = 0;
        _fireTimer = config.fireCooldown;
      }
      return;
    }

    if (_fireTimer <= 0 && _burstLeft <= 0) {
      _burstLeft = config.burst.toDouble();
      _burstTimer = 0;
      _fireTimer = config.fireCooldown * (enraged ? 0.6 : 1) + _rnd.nextDouble() * 0.4;
    }
  }

  void _updateBurst(double dt) {
    if (_burstLeft <= 0 || !game.player.alive) return;
    _burstTimer -= dt;
    if (_burstTimer > 0) return;
    _burstTimer = kind == EnemyKind.brute ? 0 : 0.12;
    _burstLeft--;
    _fire(spread: kind == EnemyKind.brute ? 0.22 : null);
  }

  void _fire({double? spread}) {
    final target = game.player.centre;
    final from = muzzle;
    var angle = atan2(target.y - from.y, target.x - from.x);
    // Poachers on level ground shoot straight; everyone else aims.
    if (kind == EnemyKind.poacher && (target.y - from.y).abs() < kTile) angle = facing > 0 ? 0 : pi;
    final s = spread ?? (1 - accuracy) * 0.3;
    angle += (_rnd.nextDouble() - 0.5) * 2 * s;
    game.world.add(Bullet(
      position: from,
      velocity: Vector2(cos(angle), sin(angle)) * config.bulletSpeed,
      team: team,
      damage: config.bulletDamage,
      sprite: game.sprites.bullet,
    ));
    game.effects.muzzleFlash(from, facing);
  }

  bool _canSee() {
    final player = game.player;
    final eye = Vector2(position.x, position.y - size.y * 0.75);
    final target = player.centre;
    final dx = target.x - eye.x;
    final dy = target.y - eye.y;
    if (dx.abs() > config.vision) return false;
    final verticalReach = switch (kind) {
      EnemyKind.poacher => 1.6 * kTile,
      EnemyKind.brute => 2.5 * kTile,
      EnemyKind.sniper || EnemyKind.warlord => 9 * kTile,
    };
    if (dy.abs() > verticalReach) return false;
    final inFront = dx.sign == facing || dx.abs() < kTile;
    if (!inFront && _alert <= 0 && !isBoss) return false;
    return _lineOfSight(eye, target);
  }

  bool _lineOfSight(Vector2 from, Vector2 to) {
    final steps = (from.distanceTo(to) / 10).ceil();
    for (var i = 1; i < steps; i++) {
      final p = from + (to - from) * (i / steps);
      if (game.level.isSolid((p.x / kTile).floor(), (p.y / kTile).floor())) return false;
    }
    return true;
  }

  /// Called when shot: turn towards the shooter even if they were behind.
  void alertFrom(Vector2 source) {
    _alert = 3;
    face((source.x - position.x).sign.toInt());
  }

  @override
  void onDeath() {
    velocity.setZero();
    _burstLeft = 0;
  }
}

/// Health bar and sniper laser drawn on top of an enemy.
class _EnemyOverlay extends Component {
  _EnemyOverlay(this.enemy) : super(priority: 100);

  final Enemy enemy;

  static final _back = Paint()..color = const Color(0xAA000000);
  static final _fill = Paint()..color = const Color(0xFFE53935);

  @override
  void render(Canvas canvas) {
    if (!enemy.alive) return;
    final w = enemy.size.x;
    if (enemy.health < enemy.maxHealth && !enemy.isBoss) {
      final y = enemy.size.y - enemy.sprite.size.y - 8;
      canvas.drawRect(Rect.fromLTWH(-4, y, w + 8, 4), _back);
      canvas.drawRect(Rect.fromLTWH(-4, y, (w + 8) * enemy.health / enemy.maxHealth, 4), _fill);
    }
    final aim = enemy.aimProgress;
    if (aim > 0) {
      final from = Offset(w / 2 + enemy.facing * w * 0.9, enemy.size.y * 0.4);
      final target = enemy.game.player.centre - enemy.position + Vector2(w / 2, enemy.size.y);
      canvas.drawLine(
        from,
        target.toOffset(),
        Paint()
          ..color = const Color(0xFFFF1744).withValues(alpha: 0.25 + 0.6 * aim)
          ..strokeWidth = 1 + aim,
      );
      canvas.drawCircle(target.toOffset(), 3 + 3 * (1 - aim), Paint()..color = const Color(0xCCFF1744));
    }
  }
}
