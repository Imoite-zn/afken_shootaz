import 'dart:math';

import 'chunks.dart';
import 'level_def.dart';
import 'tiles.dart';

enum PickupKind { ammo, grenade, health }

/// Something placed in the level at a tile position.
class Spawn<K> {
  const Spawn(this.kind, this.col, this.row);

  final K kind;
  final int col;
  final int row;
}

/// The playable map built from a [LevelDef]: a tile grid plus spawn lists.
class LevelData {
  LevelData._({
    required this.def,
    required this.grid,
    required this.playerCol,
    required this.playerRow,
    required this.exitCol,
    required this.exitRow,
    required this.enemies,
    required this.pickups,
    required this.cages,
  });

  /// Builds the level, resolving random slots deterministically so each
  /// level plays the same every time.
  factory LevelData.build(LevelDef def) {
    final rows = List.generate(kLevelRows, (_) => StringBuffer());
    for (final name in def.chunks) {
      final chunk = chunkLibrary[name];
      if (chunk == null) throw ArgumentError('Unknown chunk "$name" in level ${def.number}');
      for (var r = 0; r < kLevelRows; r++) {
        rows[r].write(chunk.rows[r]);
      }
    }
    final raw = [for (final r in rows) r.toString()];

    final rnd = Random(def.number * 7919);
    final mix = <EnemyKind>[
      for (final e in def.enemyMix.entries)
        for (var i = 0; i < e.value; i++) e.key,
    ];

    final grid = List.generate(kLevelRows, (_) => List.filled(raw.first.length, T.empty));
    final enemies = <Spawn<EnemyKind>>[];
    final pickups = <Spawn<PickupKind>>[];
    final cages = <Spawn<void>>[];
    int? pc, pr, xc, xr;

    for (var r = 0; r < kLevelRows; r++) {
      for (var c = 0; c < raw[r].length; c++) {
        final ch = raw[r][c];
        switch (ch) {
          case T.ground || T.platform || T.crate || T.water || T.thorns || T.rock || T.grass:
            grid[r][c] = ch;
          case T.player:
            pc = c;
            pr = r;
          case T.exit:
            xc = c;
            xr = r;
          case T.enemySlot:
            enemies.add(Spawn(mix[rnd.nextInt(mix.length)], c, r));
          case T.poacher:
            enemies.add(Spawn(EnemyKind.poacher, c, r));
          case T.sniper:
            enemies.add(Spawn(EnemyKind.sniper, c, r));
          case T.brute:
            enemies.add(Spawn(EnemyKind.brute, c, r));
          case T.warlord:
            enemies.add(Spawn(EnemyKind.warlord, c, r));
          case T.pickupSlot:
            final roll = rnd.nextDouble();
            final kind = roll < 0.45
                ? PickupKind.ammo
                : roll < 0.75
                    ? PickupKind.health
                    : PickupKind.grenade;
            pickups.add(Spawn(kind, c, r));
          case T.ammo:
            pickups.add(Spawn(PickupKind.ammo, c, r));
          case T.grenade:
            pickups.add(Spawn(PickupKind.grenade, c, r));
          case T.health:
            pickups.add(Spawn(PickupKind.health, c, r));
          case T.cage:
            cages.add(Spawn(null, c, r));
          case T.empty:
            break;
          default:
            throw FormatException('Illegal tile "$ch" at $c,$r in level ${def.number}');
        }
      }
    }
    if (pc == null || pr == null) throw StateError('Level ${def.number} has no player spawn');
    if (xc == null || xr == null) throw StateError('Level ${def.number} has no exit');

    return LevelData._(
      def: def,
      grid: grid,
      playerCol: pc,
      playerRow: pr,
      exitCol: xc,
      exitRow: xr,
      enemies: enemies,
      pickups: pickups,
      cages: cages,
    );
  }

  final LevelDef def;
  final List<List<String>> grid;
  final int playerCol, playerRow, exitCol, exitRow;
  final List<Spawn<EnemyKind>> enemies;
  final List<Spawn<PickupKind>> pickups;
  final List<Spawn<void>> cages;

  int get cols => grid.first.length;
  int get rows => grid.length;

  String at(int col, int row) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) return T.empty;
    return grid[row][col];
  }

  bool isSolid(int col, int row) {
    // The left and right edges act as walls so nobody walks off the map.
    if (col < 0 || col >= cols) return row >= 0;
    return T.solids.contains(at(col, row));
  }

  /// Tile cells the player can stand in: open, with head room, on something solid.
  bool canStand(int col, int row) =>
      !isSolid(col, row) &&
      !isSolid(col, row - 1) &&
      at(col, row) != T.water &&
      isSolid(col, row + 1);

  /// Breadth-first search over standing cells using conservative jump limits
  /// (see the player's physics). Used by tests to prove each level can be finished.
  bool exitReachable() {
    final start = _settle(playerCol, playerRow);
    final goal = _settle(exitCol, exitRow);
    if (start == null || goal == null) return false;
    final seen = <(int, int)>{start};
    final queue = [start];
    while (queue.isNotEmpty) {
      final (c, r) = queue.removeLast();
      if ((c, r) == goal) return true;
      for (var dc = -5; dc <= 5; dc++) {
        for (var dr = -3; dr <= 8; dr++) {
          final nc = c + dc, nr = r + dr;
          if (!canStand(nc, nr)) continue;
          final reach = dr <= -2 ? 4 : 5;
          if (dc.abs() > reach) continue;
          final next = (nc, nr);
          if (seen.add(next)) queue.add(next);
        }
      }
    }
    return false;
  }

  /// Drops from a spawn cell until standing on something.
  (int, int)? _settle(int col, int row) {
    for (var r = row; r < rows; r++) {
      if (canStand(col, r)) return (col, r);
      if (isSolid(col, r) || at(col, r) == T.water) return null;
    }
    return null;
  }
}
