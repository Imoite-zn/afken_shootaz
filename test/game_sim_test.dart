import 'dart:ui';

import 'package:afken_shootaz/game/afken_game.dart';
import 'package:afken_shootaz/game/input.dart';
import 'package:afken_shootaz/levels/level_def.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs every level headlessly with a simple bot (run right, jump, shoot)
/// and renders frames, to catch runtime errors in the engine.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final def in levels) {
    testWithGame<AfkenGame>(
      'level ${def.number} simulates and renders',
      () => AfkenGame(def: def),
      (game) async {
        game.onGameResize(Vector2(960, 480));
        await game.ready();
        expect(game.phase.value, GamePhase.playing);
        final startX = game.player.position.x;

        game.input.touch.addAll({Control.right, Control.shoot});
        for (var frame = 0; frame < 60 * 15; frame++) {
          if (frame % 40 == 0) game.input.touch.add(Control.jump);
          if (frame % 40 == 20) game.input.touch.remove(Control.jump);
          if (frame % 200 == 100) game.input.touch.add(Control.grenade);
          if (frame % 200 == 110) game.input.touch.remove(Control.grenade);
          game.update(1 / 60);
          if (frame % 60 == 0) {
            final recorder = PictureRecorder();
            game.render(Canvas(recorder));
            recorder.endRecording().dispose();
          }
          if (game.phase.value != GamePhase.playing) break;
        }

        final moved = game.player.position.x - startX;
        // ignore: avoid_print
        print('level ${def.number}: phase=${game.phase.value.name} moved=${moved.round()}px '
            'hp=${game.player.health} kills=${game.kills}/${game.enemies.length} '
            'rescued=${game.rescued}/${game.level.cages.length} score=${game.score}');
        expect(moved, greaterThan(0));
      },
    );
  }

  testWithGame<AfkenGame>(
    'the warlord fights back and can be defeated',
    () => AfkenGame(def: levels.last),
    (game) async {
      game.onGameResize(Vector2(960, 480));
      await game.ready();
      final boss = game.boss!;
      game.player.position.setValues(boss.position.x - 7 * 32, boss.position.y);
      game.player.ammo = 999;
      game.input.touch.add(Control.shoot);

      var bossFired = false;
      for (var frame = 0; frame < 60 * 60 && boss.alive; frame++) {
        // Keep facing the boss.
        final dir = boss.position.x > game.player.position.x ? Control.right : Control.left;
        game.input.touch
          ..remove(Control.left)
          ..remove(Control.right);
        if ((boss.position.x - game.player.position.x).abs() > 6 * 32) game.input.touch.add(dir);
        game.player.face(dir == Control.right ? 1 : -1);
        game.update(1 / 60);
        bossFired |= game.player.health < game.player.maxHealth;
        game.player.health = game.player.maxHealth; // keep the bot alive for the duel
      }
      expect(bossFired, isTrue, reason: 'the boss should hurt the player');
      // ignore: avoid_print
      print('boss health left: ${boss.health}/${boss.maxHealth}, kills=${game.kills}');
      expect(boss.alive, isFalse, reason: 'the boss should be beatable');
      expect(game.bossAlive, isFalse);
    },
  );
}
