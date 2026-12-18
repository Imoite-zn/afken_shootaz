import '../levels/level_def.dart';
import '../levels/tiles.dart';

/// Tunable gameplay numbers, kept in one place.
class Physics {
  Physics._();

  static const gravity = 1800.0;
  static const maxFall = 900.0;

  /// Jump apex = jumpSpeed² / (2·gravity) ≈ 4 tiles. Level reachability tests
  /// assume at most 3 tiles up, so there is a margin.
  static const jumpSpeed = 680.0;
  static const runSpeed = 200.0;
  static const coyoteTime = 0.1;
  static const jumpBuffer = 0.12;
}

class PlayerStats {
  PlayerStats._();

  static const maxHealth = 100;
  static const startAmmo = 40;
  static const startGrenades = 3;
  static const shootCooldown = 0.22;
  static const grenadeCooldown = 0.6;
  static const bulletDamage = 25;
  static const bulletSpeed = 640.0;
  static const invulnerable = 0.6;

  static const ammoPickup = 20;
  static const grenadePickup = 2;
  static const healthPickup = 35;
}

class Score {
  Score._();

  static const rescue = 500;
  static const pickup = 25;
  static const levelClear = 1000;
}

/// Per-kind enemy behaviour.
class EnemyConfig {
  const EnemyConfig({
    required this.health,
    required this.scale,
    required this.patrolSpeed,
    required this.visionTiles,
    required this.fireCooldown,
    required this.bulletDamage,
    required this.bulletSpeed,
    required this.score,
    required this.tint,
    this.chargeSpeed = 0,
    this.contactDamage = 0,
    this.burst = 1,
    this.aimTime = 0,
    this.grenadeEvery = 0,
    this.stationary = false,
  });

  final int health;
  final double scale;
  final double patrolSpeed;
  final double visionTiles;
  final double fireCooldown;
  final int bulletDamage;
  final double bulletSpeed;
  final int score;

  /// ARGB multiply tint applied to the base enemy sprite.
  final int tint;

  final double chargeSpeed;
  final int contactDamage;
  final int burst;

  /// Snipers show a laser sight this long before firing.
  final double aimTime;
  final double grenadeEvery;
  final bool stationary;

  double get vision => visionTiles * kTile;

  static const byKind = <EnemyKind, EnemyConfig>{
    EnemyKind.poacher: EnemyConfig(
      health: 100,
      scale: 1.2,
      patrolSpeed: 70,
      visionTiles: 7,
      fireCooldown: 0.9,
      bulletDamage: 10,
      bulletSpeed: 420,
      score: 100,
      tint: 0xFFFFFFFF,
    ),
    EnemyKind.sniper: EnemyConfig(
      health: 80,
      scale: 1.2,
      patrolSpeed: 0,
      visionTiles: 13,
      fireCooldown: 2.2,
      bulletDamage: 22,
      bulletSpeed: 820,
      score: 150,
      tint: 0xFF9DB0C8,
      aimTime: 0.7,
      stationary: true,
    ),
    EnemyKind.brute: EnemyConfig(
      health: 260,
      scale: 1.5,
      patrolSpeed: 55,
      visionTiles: 6,
      fireCooldown: 1.6,
      bulletDamage: 14,
      bulletSpeed: 380,
      score: 250,
      tint: 0xFF8A6A5A,
      chargeSpeed: 165,
      contactDamage: 20,
      burst: 3,
    ),
    EnemyKind.warlord: EnemyConfig(
      health: 1400,
      scale: 2.1,
      patrolSpeed: 80,
      visionTiles: 16,
      fireCooldown: 1.5,
      bulletDamage: 14,
      bulletSpeed: 480,
      score: 3000,
      tint: 0xFFE8B84A,
      chargeSpeed: 150,
      contactDamage: 25,
      burst: 4,
      grenadeEvery: 3.5,
    ),
  };
}
