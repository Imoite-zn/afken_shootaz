import 'package:afken_shootaz/levels/chunks.dart';
import 'package:afken_shootaz/levels/level_data.dart';
import 'package:afken_shootaz/levels/level_def.dart';
import 'package:afken_shootaz/levels/tiles.dart';
import 'package:afken_shootaz/theme/biome.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('chunks', () {
    for (final chunk in chunkLibrary.values) {
      test('${chunk.name} is well formed', () {
        expect(chunk.rows.length, kLevelRows);
        for (final row in chunk.rows) {
          expect(row.length, chunk.width, reason: 'row "$row" has the wrong width');
          for (final ch in row.split('')) {
            expect(T.legal, contains(ch), reason: 'illegal tile "$ch"');
          }
        }
        // Edges join at ground level.
        expect(chunk.rows[12][0], T.ground, reason: 'left edge must be ground');
        expect(chunk.rows[12][chunk.width - 1], T.ground, reason: 'right edge must be ground');
      });
    }
  });

  group('levels', () {
    test('are numbered in order', () {
      for (var i = 0; i < levels.length; i++) {
        expect(levels[i].number, i + 1);
      }
      expect(levels.length, greaterThanOrEqualTo(8));
    });

    for (final def in levels) {
      test('level ${def.number} (${def.title}) builds and can be finished', () {
        final data = LevelData.build(def);
        expect(data.enemies, isNotEmpty);
        expect(data.cages, isNotEmpty, reason: 'every level has animals to rescue');
        expect(data.exitReachable(), isTrue);
      });
    }

    test('only the last level has the warlord', () {
      for (final def in levels) {
        final data = LevelData.build(def);
        final hasBoss = data.enemies.any((e) => e.kind == EnemyKind.warlord);
        expect(hasBoss, def == levels.last);
      }
    });

    test('reachability check rejects an impossible chasm', () {
      chunkLibrary['testChasm'] = Chunk('testChasm', [
        '..........',
        '##......##',
        '##......##',
        '##......##',
      ]);
      addTearDown(() => chunkLibrary.remove('testChasm'));
      const def = LevelDef(
        number: 99,
        title: 'Chasm',
        biome: Biome.sahara,
        briefing: '',
        chunks: ['start', 'testChasm', 'end'],
        enemyMix: {EnemyKind.poacher: 1},
      );
      expect(LevelData.build(def).exitReachable(), isFalse);
    });

    test('levels get longer as they go', () {
      final first = LevelData.build(levels.first).cols;
      final last = LevelData.build(levels[levels.length - 2]).cols;
      expect(last, greaterThan(first));
    });
  });
}
