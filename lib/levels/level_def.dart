import '../theme/biome.dart';

/// Types of poacher the player faces.
enum EnemyKind { poacher, sniper, brute, warlord }

/// Static description of one level: where it is, how it is built from
/// chunks and how hard it is.
class LevelDef {
  const LevelDef({
    required this.number,
    required this.title,
    required this.biome,
    required this.briefing,
    required this.chunks,
    required this.enemyMix,
    this.enemyHealthScale = 1.0,
    this.enemyAccuracy = 0.6,
  });

  final int number;
  final String title;
  final Biome biome;
  final String briefing;

  /// Chunk names from [chunkLibrary], left to right.
  final List<String> chunks;

  /// Relative weights used to fill generic enemy slots.
  final Map<EnemyKind, int> enemyMix;

  final double enemyHealthScale;

  /// 0..1 — how tightly enemy bullets group around the player.
  final double enemyAccuracy;
}

const levels = <LevelDef>[
  LevelDef(
    number: 1,
    title: 'First Patrol',
    biome: Biome.savannaDawn,
    briefing: 'Dawn breaks over the Mara. Poachers have set traps near the '
        'river crossing. Free the caged animals and reach the ranger post.',
    chunks: ['start', 'flat', 'steps', 'cage', 'gap', 'flat', 'crates', 'end'],
    enemyMix: {EnemyKind.poacher: 1},
    enemyHealthScale: 0.75,
    enemyAccuracy: 0.4,
  ),
  LevelDef(
    number: 2,
    title: 'Plains of Plenty',
    biome: Biome.serengeti,
    briefing: 'The great migration crosses the Serengeti under the gaze of '
        'Kilimanjaro. Marksmen hide on the kopjes — watch the high ground.',
    chunks: [
      'start', 'flat', 'thorns', 'gap', 'cage', 'steps', 'tower', //
      'flatDuo', 'cageHigh', 'gapPlatforms', 'end',
    ],
    enemyMix: {EnemyKind.poacher: 4, EnemyKind.sniper: 1},
    enemyAccuracy: 0.5,
  ),
  LevelDef(
    number: 3,
    title: 'Sea of Sand',
    biome: Biome.sahara,
    briefing: 'A smuggling caravan is moving across the Sahara. Heavies guard '
        'the crates — grenades will crack them open.',
    chunks: [
      'start', 'flatDuo', 'steps', 'crates', 'ridge', 'cage', 'gap', //
      'bunker', 'tower', 'cageHigh', 'thorns', 'end',
    ],
    enemyMix: {EnemyKind.poacher: 4, EnemyKind.sniper: 1, EnemyKind.brute: 1},
    enemyAccuracy: 0.55,
  ),
  LevelDef(
    number: 4,
    title: 'Delta Ambush',
    biome: Biome.okavango,
    briefing: 'Dusk in the Okavango. The channels run deep — mind your '
        'footing, the crocodiles are not on our side.',
    chunks: [
      'start', 'flat', 'water', 'cage', 'ambush', 'waterLong', 'steps', //
      'gapPlatforms', 'cageHigh', 'water', 'flatDuo', 'end',
    ],
    enemyMix: {EnemyKind.poacher: 3, EnemyKind.sniper: 1, EnemyKind.brute: 1},
    enemyHealthScale: 1.1,
    enemyAccuracy: 0.6,
  ),
  LevelDef(
    number: 5,
    title: 'Heart of the Forest',
    biome: Biome.congo,
    briefing: 'Deep in the Congo, a gang hunts forest elephants and gorillas. '
        'Visibility is low and the brutes are many.',
    chunks: [
      'start', 'ambush', 'climb', 'cage', 'bunker', 'crates', 'gap', //
      'cageHigh', 'ridge', 'flatDuo', 'climb', 'cage', 'end',
    ],
    enemyMix: {EnemyKind.poacher: 3, EnemyKind.sniper: 1, EnemyKind.brute: 2},
    enemyHealthScale: 1.2,
    enemyAccuracy: 0.65,
  ),
  LevelDef(
    number: 6,
    title: 'The Smoke That Thunders',
    biome: Biome.victoriaFalls,
    briefing: 'Mosi-oa-Tunya roars beside you. Cross the gorge on the rocks '
        'and stop the poachers before they reach the border.',
    chunks: [
      'start', 'water', 'cliffDrop', 'cage', 'waterLong', 'tower', 'gap', //
      'gapPlatforms', 'cageHigh', 'waterLong', 'ambush', 'water', 'end',
    ],
    enemyMix: {EnemyKind.poacher: 3, EnemyKind.sniper: 2, EnemyKind.brute: 1},
    enemyHealthScale: 1.3,
    enemyAccuracy: 0.7,
  ),
  LevelDef(
    number: 7,
    title: 'Roof of Africa',
    biome: Biome.kilimanjaro,
    briefing: 'Climb through the giant lobelias to Uhuru Peak, where the '
        'warlord keeps his lookouts. Thin air, sharp shooters.',
    chunks: [
      'start', 'steps', 'ridge', 'cage', 'climb', 'tower', 'cliffDrop', //
      'thorns', 'ridge', 'cageHigh', 'bunker', 'climb', 'ambush', 'end',
    ],
    enemyMix: {EnemyKind.poacher: 2, EnemyKind.sniper: 2, EnemyKind.brute: 2},
    enemyHealthScale: 1.4,
    enemyAccuracy: 0.75,
  ),
  LevelDef(
    number: 8,
    title: "Warlord's Camp",
    biome: Biome.warlordCamp,
    briefing: 'Night has fallen. The poacher warlord himself guards the last '
        'cages. End this — for the herds, for the land.',
    chunks: [
      'start', 'ambush', 'bunker', 'cage', 'crates', 'tower', 'flatDuo', //
      'cageHigh', 'bossArena', 'end',
    ],
    enemyMix: {EnemyKind.poacher: 2, EnemyKind.sniper: 1, EnemyKind.brute: 2},
    enemyHealthScale: 1.5,
    enemyAccuracy: 0.8,
  ),
];
