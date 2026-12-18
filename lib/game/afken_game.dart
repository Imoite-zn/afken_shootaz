import 'dart:async';
import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show KeyEventResult;

import '../levels/level_data.dart';
import '../levels/level_def.dart';
import '../levels/tiles.dart';
import '../theme/palette.dart';
import 'actors/character.dart';
import 'actors/enemy.dart';
import 'actors/items.dart';
import 'actors/player.dart';
import 'actors/projectiles.dart';
import 'art/sprites.dart';
import 'art/tileset.dart';
import 'config.dart';
import 'input.dart';
import 'world/backdrop.dart';
import 'world/effects.dart';
import 'world/tile_map.dart';

enum GamePhase { loading, playing, paused, won, lost }

/// Snapshot of everything the Flutter HUD shows.
@immutable
class HudState {
  const HudState({
    this.health = 1,
    this.ammo = 0,
    this.grenades = 0,
    this.score = 0,
    this.rescued = 0,
    this.cages = 0,
    this.kills = 0,
    this.enemies = 0,
    this.bossHealth,
  });

  final double health;
  final int ammo;
  final int grenades;
  final int score;
  final int rescued;
  final int cages;
  final int kills;
  final int enemies;

  /// 0..1 while the warlord is on screen, otherwise null.
  final double? bossHealth;
}

/// Final tally shown on the victory screen and saved to progress.
class LevelResult {
  const LevelResult({
    required this.score,
    required this.stars,
    required this.rescued,
    required this.cages,
    required this.kills,
    required this.enemies,
    required this.seconds,
  });

  final int score;
  final int stars;
  final int rescued;
  final int cages;
  final int kills;
  final int enemies;
  final double seconds;
}

/// The Flame game for one level.
class AfkenGame extends FlameGame with KeyboardEvents {
  AfkenGame({required this.def, ControlState? input}) : input = input ?? ControlState();

  final LevelDef def;
  final ControlState input;

  final hud = ValueNotifier(const HudState());
  final phase = ValueNotifier(GamePhase.loading);
  LevelResult? result;

  late final LevelData level;
  late final GameSprites sprites;
  late final Effects effects;
  late final Player player;
  final enemies = <Enemy>[];

  int score = 0;
  int kills = 0;
  int rescued = 0;
  double _time = 0;
  bool _hudDirty = true;
  bool _ready = false;

  /// While true the world is frozen but still drawn (e.g. behind the briefing).
  bool hold = false;
  final _crateHealth = <int, int>{};

  double _shake = 0;
  final _rnd = Random();
  double _lookAhead = 0;

  /// World units visible vertically: slightly less than the level height so
  /// the characters read well on phones; the camera follows vertically.
  static const _viewHeight = kLevelRows * kTile * 0.9;

  Enemy? get boss => enemies.where((e) => e.isBoss).firstOrNull;
  bool get bossAlive => boss?.alive ?? false;

  @override
  Future<void> onLoad() async {
    images.prefix = 'assets/img/';
    sprites = GameSprites(images);
    await sprites.load();

    level = LevelData.build(def);
    camera.viewfinder.anchor = Anchor.center;
    camera.viewfinder.visibleGameSize = Vector2(0, _viewHeight);
    camera.backdrop = Backdrop(def.biome);

    world.add(TileMap(Tileset(def.biome)));
    world.add(effects = Effects());

    for (final p in level.pickups) {
      world.add(Pickup(
        kind: p.kind,
        position: _tileCentre(p.col, p.row),
        sprite: switch (p.kind) {
          PickupKind.ammo => sprites.ammoBox,
          PickupKind.grenade => sprites.grenadeBox,
          PickupKind.health => sprites.healthBox,
        },
      ));
    }
    for (var i = 0; i < level.cages.length; i++) {
      final c = level.cages[i];
      world.add(Cage(position: _tileFeet(c.col, c.row), animal: Animal.values[(i + def.number) % Animal.values.length]));
    }
    world.add(ExitPost(position: _tileFeet(level.exitCol, level.exitRow), sprite: sprites.exitSign));

    for (var i = 0; i < level.enemies.length; i++) {
      final e = level.enemies[i];
      final enemy = Enemy(
        kind: e.kind,
        position: _tileFeet(e.col, e.row),
        sprites: sprites,
        healthScale: def.enemyHealthScale,
        accuracy: def.enemyAccuracy,
        seed: def.number * 100 + i,
      );
      enemies.add(enemy);
      world.add(enemy);
    }

    player = Player(position: _tileFeet(level.playerCol, level.playerRow), sprites: sprites, input: input);
    world.add(player);
    camera.viewfinder.position = Vector2(player.position.x, kLevelRows * kTile - _viewHeight / 2);

    _ready = true;
    phase.value = GamePhase.playing;
    _publishHud();
  }

  Vector2 _tileFeet(int col, int row) => Vector2((col + 0.5) * kTile, (row + 1) * kTile);
  Vector2 _tileCentre(int col, int row) => Vector2((col + 0.5) * kTile, (row + 0.5) * kTile);

  @override
  void update(double dt) {
    // Clamp long frames so nothing tunnels through tiles.
    final running = _ready && !hold && phase.value == GamePhase.playing;
    final step = running ? min(dt, 1 / 30) : 0.0;
    super.update(step);
    if (running) _time += dt;
    _updateCamera(step);
    if (_hudDirty) _publishHud();
  }

  void _updateCamera(double dt) {
    if (!_ready) return;
    final vf = camera.viewfinder;
    final halfW = size.x / vf.zoom / 2;
    final worldW = level.cols * kTile;
    _lookAhead += (player.facing * 60 - _lookAhead) * min(1, dt * 2.5);
    var x = vf.position.x + (player.position.x + _lookAhead - vf.position.x) * min(1, dt * 6);
    x = halfW * 2 >= worldW ? worldW / 2 : x.clamp(halfW, worldW - halfW);
    const halfH = _viewHeight / 2;
    final targetY = (player.position.y - kTile * 2).clamp(halfH, kLevelRows * kTile - halfH);
    var y = vf.position.y + (targetY - vf.position.y) * min(1, dt * 4);
    if (_shake > 0) {
      x += (_rnd.nextDouble() - 0.5) * _shake;
      y += (_rnd.nextDouble() - 0.5) * _shake;
      _shake = max(0, _shake - dt * 30);
    }
    vf.position = Vector2(x, y);

    final b = boss;
    if (b != null) {
      final onScreen = b.alive && (b.position.x - x).abs() < halfW + 40;
      final shown = hud.value.bossHealth != null;
      if (onScreen || shown) _hudDirty = true;
    }
  }

  void shake(double amount) => _shake = max(_shake, amount);

  void hudChanged() => _hudDirty = true;

  void _publishHud() {
    _hudDirty = false;
    if (!_ready) return;
    final b = boss;
    final vfx = camera.viewfinder.position.x;
    final bossVisible = b != null && b.alive && (b.position.x - vfx).abs() < size.x / camera.viewfinder.zoom / 2 + 40;
    hud.value = HudState(
      health: player.health / player.maxHealth,
      ammo: player.ammo,
      grenades: player.grenades,
      score: score,
      rescued: rescued,
      cages: level.cages.length,
      kills: kills,
      enemies: enemies.length,
      bossHealth: bossVisible ? b.health / b.maxHealth : null,
    );
  }

  // ------------------------------------------------------------ combat

  void onBulletHit(Character target, Bullet bullet) {
    if (target is Enemy) {
      target.alertFrom(bullet.position - bullet.velocity);
      effects.blood(bullet.position.clone());
      if (target.takeDamage(bullet.damage)) onEnemyKilled(target);
      if (target.isBoss) hudChanged();
    } else if (target is Player) {
      effects.blood(bullet.position.clone());
      target.hurt(bullet.damage, fromDirection: bullet.velocity.x.sign.toInt());
    }
  }

  void explode(Vector2 at, Team team) {
    effects.explosion(at);
    shake(12);
    const radius = 2.8 * kTile;

    if (team == Team.ranger) {
      for (final e in enemies) {
        if (!e.alive) continue;
        final d = e.centre.distanceTo(at);
        if (d > radius + e.size.x / 2) continue;
        final dmg = (130 * (1 - d / (radius * 1.4))).round().clamp(35, 130);
        e.alertFrom(at);
        if (e.takeDamage(dmg)) onEnemyKilled(e);
        e.velocity.y = -250;
      }
      if (bossAlive) hudChanged();
    }
    if (player.alive) {
      final d = player.centre.distanceTo(at);
      if (d < radius) {
        final dmg = ((team == Team.ranger ? 30 : 40) * (1 - d / (radius * 1.4))).round().clamp(10, 40);
        player.hurt(dmg, fromDirection: (player.position.x - at.x).sign.toInt(), knockUp: true);
      }
    }

    // Blast crates apart.
    final c0 = ((at.x - radius) / kTile).floor(), c1 = ((at.x + radius) / kTile).floor();
    final r0 = ((at.y - radius) / kTile).floor(), r1 = ((at.y + radius) / kTile).floor();
    for (var c = c0; c <= c1; c++) {
      for (var r = r0; r <= r1; r++) {
        if (level.at(c, r) != T.crate) continue;
        final centre = _tileCentre(c, r);
        if (centre.distanceTo(at) <= radius) damageCrate(c, r, 99);
      }
    }
  }

  void damageCrate(int col, int row, int amount) {
    final key = row * 100000 + col;
    final hp = (_crateHealth[key] ?? 5) - amount;
    _crateHealth[key] = hp;
    if (hp > 0) return;
    level.grid[row][col] = T.empty;
    effects.debris(_tileCentre(col, row));
    score += 10;
    hudChanged();
  }

  void onEnemyKilled(Enemy enemy, {bool silent = false}) {
    kills++;
    score += enemy.config.score;
    if (!silent) {
      effects.floatingText(enemy.position.clone()..y -= enemy.size.y + 10, '+${enemy.config.score}',
          colour: AfricanColors.kenteGold);
    }
    // Poachers sometimes drop supplies.
    if (!silent && !enemy.isBoss && _rnd.nextDouble() < 0.35) {
      final kind = _rnd.nextDouble() < 0.75 ? PickupKind.ammo : PickupKind.grenade;
      world.add(Pickup(
        kind: kind,
        position: enemy.position.clone()..y -= 14,
        sprite: kind == PickupKind.ammo ? sprites.ammoBox : sprites.grenadeBox,
      ));
    }
    if (enemy.isBoss) {
      shake(20);
      effects.confetti(enemy.centre);
      effects.floatingText(enemy.centre..y -= 60, 'The warlord has fallen!', colour: AfricanColors.kenteGold, fontSize: 20);
    }
    hudChanged();
  }

  void collect(Pickup pickup) {
    switch (pickup.kind) {
      case PickupKind.ammo:
        player.ammo += PlayerStats.ammoPickup;
        effects.floatingText(pickup.position.clone(), '+${PlayerStats.ammoPickup} ammo');
      case PickupKind.grenade:
        player.grenades += PlayerStats.grenadePickup;
        effects.floatingText(pickup.position.clone(), '+${PlayerStats.grenadePickup} grenades');
      case PickupKind.health:
        player.heal(PlayerStats.healthPickup);
        effects.floatingText(pickup.position.clone(), '+health', colour: const Color(0xFF81C784));
    }
    score += Score.pickup;
    hudChanged();
  }

  static const _thanks = ['Asante!', 'Ahsante sana!', 'Uhuru!', 'Huru!'];

  void rescue(Cage cage) {
    rescued++;
    score += Score.rescue;
    effects.confetti(cage.position.clone()..y -= 20);
    effects.floatingText(cage.position.clone()..y -= 50, _thanks[rescued % _thanks.length],
        colour: AfricanColors.kenteGold, fontSize: 18);
    hudChanged();
  }

  // ------------------------------------------------------------ flow

  void completeLevel() {
    if (phase.value != GamePhase.playing) return;
    final allRescued = rescued == level.cages.length;
    final allDefeated = kills == enemies.length;
    final healthBonus = (player.health * 5).round();
    score += Score.levelClear + healthBonus;
    result = LevelResult(
      score: score,
      stars: 1 + (allRescued ? 1 : 0) + (allDefeated ? 1 : 0),
      rescued: rescued,
      cages: level.cages.length,
      kills: kills,
      enemies: enemies.length,
      seconds: _time,
    );
    _publishHud();
    input.reset();
    phase.value = GamePhase.won;
  }

  void onPlayerDied() {
    if (phase.value != GamePhase.playing) return;
    input.reset();
    phase.value = GamePhase.lost;
  }

  void pause() {
    if (phase.value != GamePhase.playing) return;
    input.reset();
    phase.value = GamePhase.paused;
  }

  void resume() {
    if (phase.value != GamePhase.paused) return;
    phase.value = GamePhase.playing;
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.escape || event.logicalKey == LogicalKeyboardKey.keyP)) {
      phase.value == GamePhase.paused ? resume() : pause();
      return KeyEventResult.handled;
    }
    input.fromKeys(keysPressed);
    return KeyEventResult.handled;
  }
}
