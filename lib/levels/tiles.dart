/// Characters used in level chunk maps.
///
/// Levels are authored as ASCII so they are easy to read, diff and tweak.
class T {
  T._();

  static const empty = '.';
  static const ground = '#';
  static const platform = '=';
  static const crate = 'B';
  static const water = '~';
  static const thorns = '^';
  static const rock = 'r';
  static const grass = 'g';

  static const player = 'P';
  static const enemySlot = 'e';
  static const poacher = 'E';
  static const sniper = 'S';
  static const brute = 'T';
  static const warlord = 'W';

  static const pickupSlot = '?';
  static const ammo = 'a';
  static const grenade = 'n';
  static const health = 'h';

  static const cage = 'C';
  static const exit = 'X';

  static const solids = {ground, platform, crate};

  static const legal = {
    empty, ground, platform, crate, water, thorns, rock, grass, //
    player, enemySlot, poacher, sniper, brute, warlord, //
    pickupSlot, ammo, grenade, health, cage, exit,
  };
}

/// Number of tile rows in every level.
const kLevelRows = 15;

/// Size of one tile in world units.
const double kTile = 32;
