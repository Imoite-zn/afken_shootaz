import 'dart:ui';

/// Kinds of far-away horizon silhouettes.
enum Horizon { kilimanjaro, plains, dunes, rainforest, cliffs, peaks, camp }

/// Kinds of mid-ground scenery.
enum Scenery { acacia, baobab, palms, jungle, reeds, pines, tents }

/// Ambient particles floating over the level.
enum Ambience { dust, sand, fireflies, leaves, mist, snow, embers }

/// A visual region of Africa that a level takes place in.
///
/// Everything a level needs to look the part lives here: sky, horizon,
/// scenery, ground colours and the ambient particles.
class Biome {
  const Biome({
    required this.id,
    required this.name,
    required this.swahili,
    required this.skyTop,
    required this.skyBottom,
    required this.sunColor,
    required this.sunY,
    required this.sunRadius,
    required this.horizon,
    required this.horizonColor,
    required this.scenery,
    required this.sceneryColor,
    required this.nearColor,
    required this.surface,
    required this.soil,
    required this.soilDark,
    required this.speckle,
    required this.water,
    required this.ambience,
    this.night = false,
    this.horizonAccent,
  });

  final String id;
  final String name;

  /// Swahili flavour text shown on the level card.
  final String swahili;

  final Color skyTop;
  final Color skyBottom;
  final Color sunColor;

  /// Sun (or moon) height as a fraction of the screen height.
  final double sunY;
  final double sunRadius;

  final Horizon horizon;
  final Color horizonColor;

  /// Optional highlight on the horizon (snow cap, dune crest…).
  final Color? horizonAccent;

  final Scenery scenery;
  final Color sceneryColor;
  final Color nearColor;

  // Ground tiles
  final Color surface;
  final Color soil;
  final Color soilDark;
  final Color speckle;
  final Color water;

  final Ambience ambience;
  final bool night;

  static const savannaDawn = Biome(
    id: 'mara',
    name: 'Maasai Mara',
    swahili: 'Alfajiri — dawn',
    skyTop: Color(0xFF3B2A5A),
    skyBottom: Color(0xFFFF9A4D),
    sunColor: Color(0xFFFFD27A),
    sunY: 0.62,
    sunRadius: 70,
    horizon: Horizon.plains,
    horizonColor: Color(0xFF6B3A4A),
    scenery: Scenery.acacia,
    sceneryColor: Color(0xFF2B1A22),
    nearColor: Color(0xFF3A2216),
    surface: Color(0xFFD9A33A),
    soil: Color(0xFFA2471F),
    soilDark: Color(0xFF6E2C12),
    speckle: Color(0xFFC86A3A),
    water: Color(0xFF4A90A8),
    ambience: Ambience.dust,
  );

  static const serengeti = Biome(
    id: 'serengeti',
    name: 'Serengeti Plains',
    swahili: 'Mchana — midday',
    skyTop: Color(0xFF3E8ED0),
    skyBottom: Color(0xFFF3E2B3),
    sunColor: Color(0xFFFFF4C9),
    sunY: 0.18,
    sunRadius: 40,
    horizon: Horizon.kilimanjaro,
    horizonColor: Color(0xFF7C8FB0),
    horizonAccent: Color(0xFFF4F7FB),
    scenery: Scenery.acacia,
    sceneryColor: Color(0xFF55602F),
    nearColor: Color(0xFFB9962E),
    surface: Color(0xFFC9B24A),
    soil: Color(0xFFB05A2A),
    soilDark: Color(0xFF7A3517),
    speckle: Color(0xFFD08048),
    water: Color(0xFF4A90A8),
    ambience: Ambience.dust,
  );

  static const sahara = Biome(
    id: 'sahara',
    name: 'Sahara Dunes',
    swahili: 'Jangwa — desert',
    skyTop: Color(0xFF2F7EC1),
    skyBottom: Color(0xFFF7D9A0),
    sunColor: Color(0xFFFFFBE5),
    sunY: 0.14,
    sunRadius: 46,
    horizon: Horizon.dunes,
    horizonColor: Color(0xFFD79A55),
    horizonAccent: Color(0xFFF0C27A),
    scenery: Scenery.palms,
    sceneryColor: Color(0xFF6B4A23),
    nearColor: Color(0xFFC98A45),
    surface: Color(0xFFF1CF85),
    soil: Color(0xFFDDA35A),
    soilDark: Color(0xFFB97A3A),
    speckle: Color(0xFFF6DFA8),
    water: Color(0xFF3FA7A0),
    ambience: Ambience.sand,
  );

  static const okavango = Biome(
    id: 'okavango',
    name: 'Okavango Delta',
    swahili: 'Bwawa — wetlands',
    skyTop: Color(0xFF5C3D7A),
    skyBottom: Color(0xFFF08A6C),
    sunColor: Color(0xFFFFC07A),
    sunY: 0.55,
    sunRadius: 60,
    horizon: Horizon.plains,
    horizonColor: Color(0xFF4F3B5E),
    scenery: Scenery.reeds,
    sceneryColor: Color(0xFF2F3A2A),
    nearColor: Color(0xFF26331F),
    surface: Color(0xFF6E9A3A),
    soil: Color(0xFF5B4128),
    soilDark: Color(0xFF3A2918),
    speckle: Color(0xFF7A5A38),
    water: Color(0xFF3C7C8C),
    ambience: Ambience.fireflies,
  );

  static const congo = Biome(
    id: 'congo',
    name: 'Congo Rainforest',
    swahili: 'Msitu — forest',
    skyTop: Color(0xFF0F3B2E),
    skyBottom: Color(0xFF5E9E6B),
    sunColor: Color(0xFFE6F5C8),
    sunY: 0.12,
    sunRadius: 30,
    horizon: Horizon.rainforest,
    horizonColor: Color(0xFF1C4A33),
    scenery: Scenery.jungle,
    sceneryColor: Color(0xFF123222),
    nearColor: Color(0xFF0B2016),
    surface: Color(0xFF3E8E3A),
    soil: Color(0xFF4B2F1E),
    soilDark: Color(0xFF2C1A10),
    speckle: Color(0xFF5E4029),
    water: Color(0xFF2E6B5E),
    ambience: Ambience.leaves,
  );

  static const victoriaFalls = Biome(
    id: 'falls',
    name: 'Victoria Falls',
    swahili: 'Mosi-oa-Tunya — the smoke that thunders',
    skyTop: Color(0xFF4A8FC9),
    skyBottom: Color(0xFFCFE7EF),
    sunColor: Color(0xFFFFFFFF),
    sunY: 0.16,
    sunRadius: 34,
    horizon: Horizon.cliffs,
    horizonColor: Color(0xFF6C5A4C),
    horizonAccent: Color(0xFFE8F6FB),
    scenery: Scenery.jungle,
    sceneryColor: Color(0xFF2E5A37),
    nearColor: Color(0xFF1F3D25),
    surface: Color(0xFF5AA046),
    soil: Color(0xFF6B5444),
    soilDark: Color(0xFF45352A),
    speckle: Color(0xFF8A7060),
    water: Color(0xFF5FB4D6),
    ambience: Ambience.mist,
  );

  static const kilimanjaro = Biome(
    id: 'kili',
    name: 'Kilimanjaro Ascent',
    swahili: 'Kibo — the summit',
    skyTop: Color(0xFF1B2A55),
    skyBottom: Color(0xFF9DB5D9),
    sunColor: Color(0xFFFFF0D0),
    sunY: 0.2,
    sunRadius: 36,
    horizon: Horizon.peaks,
    horizonColor: Color(0xFF55607E),
    horizonAccent: Color(0xFFF7FAFF),
    scenery: Scenery.pines,
    sceneryColor: Color(0xFF26324A),
    nearColor: Color(0xFF1A2236),
    surface: Color(0xFFEFF4FA),
    soil: Color(0xFF5C5A63),
    soilDark: Color(0xFF3A3940),
    speckle: Color(0xFF77757F),
    water: Color(0xFF7FB6D9),
    ambience: Ambience.snow,
  );

  static const warlordCamp = Biome(
    id: 'camp',
    name: "Warlord's Camp",
    swahili: 'Usiku — night',
    skyTop: Color(0xFF07081A),
    skyBottom: Color(0xFF3A1C3A),
    sunColor: Color(0xFFF3EBD0),
    sunY: 0.2,
    sunRadius: 32,
    horizon: Horizon.camp,
    horizonColor: Color(0xFF1A1426),
    scenery: Scenery.tents,
    sceneryColor: Color(0xFF120E1C),
    nearColor: Color(0xFF0A0812),
    surface: Color(0xFF8A6A3A),
    soil: Color(0xFF5A2E1E),
    soilDark: Color(0xFF341A10),
    speckle: Color(0xFF7A4A30),
    water: Color(0xFF2A3A5A),
    ambience: Ambience.embers,
    night: true,
  );

  static const all = [
    savannaDawn,
    serengeti,
    sahara,
    okavango,
    congo,
    victoriaFalls,
    kilimanjaro,
    warlordCamp,
  ];
}
