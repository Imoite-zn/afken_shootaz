import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';

enum ActorAnim { idle, run, jump, death }

/// Frame counts of the bundled character sprite sheets.
const _frames = {
  ActorAnim.idle: 5,
  ActorAnim.run: 6,
  ActorAnim.jump: 1,
  ActorAnim.death: 8,
};

const _folders = {
  ActorAnim.idle: 'Idle',
  ActorAnim.run: 'Run',
  ActorAnim.jump: 'Jump',
  ActorAnim.death: 'Death',
};

/// Loads every image the game uses, once, and hands out animations.
class GameSprites {
  GameSprites(this.images);

  final Images images;

  late final Map<ActorAnim, List<Sprite>> player;
  late final Map<ActorAnim, List<Sprite>> enemy;
  late final List<Sprite> explosion;
  late final Sprite bullet;
  late final Sprite grenade;
  late final Sprite ammoBox;
  late final Sprite grenadeBox;
  late final Sprite healthBox;
  late final Sprite crate;
  late final Sprite rock;
  late final Sprite boulder;
  late final Sprite grass;
  late final Sprite exitSign;

  Future<void> load() async {
    player = await _actor('player');
    enemy = await _actor('enemy');
    explosion = [for (var i = 1; i <= 5; i++) Sprite(await images.load('explosion/exp$i.png'))];
    bullet = Sprite(await images.load('icons/bullet.png'));
    grenade = Sprite(await images.load('icons/grenade.png'));
    ammoBox = Sprite(await images.load('icons/ammo_box.png'));
    grenadeBox = Sprite(await images.load('icons/grenade_box.png'));
    healthBox = Sprite(await images.load('icons/health_box.png'));
    crate = Sprite(await images.load('tile/12.png'));
    rock = Sprite(await images.load('tile/11.png'));
    boulder = Sprite(await images.load('tile/13.png'));
    grass = Sprite(await images.load('tile/14.png'));
    exitSign = Sprite(await images.load('tile/20.png'));
  }

  Future<Map<ActorAnim, List<Sprite>>> _actor(String who) async {
    final result = <ActorAnim, List<Sprite>>{};
    for (final anim in ActorAnim.values) {
      result[anim] = [
        for (var i = 0; i < _frames[anim]!; i++)
          Sprite(await images.load('$who/${_folders[anim]}/$i.png')),
      ];
    }
    return result;
  }

  static Map<ActorAnim, SpriteAnimation> animations(Map<ActorAnim, List<Sprite>> frames) {
    return {
      ActorAnim.idle: SpriteAnimation.spriteList(frames[ActorAnim.idle]!, stepTime: 0.12),
      ActorAnim.run: SpriteAnimation.spriteList(frames[ActorAnim.run]!, stepTime: 0.08),
      ActorAnim.jump: SpriteAnimation.spriteList(frames[ActorAnim.jump]!, stepTime: 1),
      ActorAnim.death: SpriteAnimation.spriteList(frames[ActorAnim.death]!, stepTime: 0.09, loop: false),
    };
  }
}

/// Multiply tint used to dress the base sprites per enemy kind.
ColorFilter? tintFilter(int argb) =>
    argb == 0xFFFFFFFF ? null : ColorFilter.mode(Color(argb), BlendMode.modulate);

/// Filter used for the brief white flash when an actor takes damage.
const hitFlash = ColorFilter.matrix(<double>[
  1, 0, 0, 0, 180, //
  0, 1, 0, 0, 180,
  0, 0, 1, 0, 180,
  0, 0, 0, 1, 0,
]);
