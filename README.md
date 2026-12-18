# Afken ShootaZ

A 2D side-scrolling shooter for mobile, set across Africa. You play a wildlife
ranger who frees caged animals and stops poachers on a journey from the Maasai
Mara to the warlord's camp.

Built with Flutter and the [Flame](https://flame-engine.org) engine.

## Levels

| # | Level | Biome | New threats |
|---|-------|-------|-------------|
| 1 | First Patrol | Maasai Mara at dawn | Poachers, pits |
| 2 | Plains of Plenty | Serengeti, under Kilimanjaro | Snipers on towers, thorn bushes |
| 3 | Sea of Sand | Sahara dunes | Brutes, crate bunkers |
| 4 | Delta Ambush | Okavango Delta at dusk | Deep water crossings |
| 5 | Heart of the Forest | Congo rainforest | More brutes, climbing |
| 6 | The Smoke That Thunders | Victoria Falls | Gorges and cliff drops |
| 7 | Roof of Africa | Kilimanjaro ascent | Sniper ridges in the snow |
| 8 | Warlord's Camp | Night | The warlord (boss) |

Each level awards up to three stars: reach the ranger post, free every
animal, and stop every poacher. Clearing a level unlocks the next, and
progress is saved on the device.

## Controls

- **Touch:** arrows to move, plus JUMP, SHOOT and GRENADE buttons (multi-touch).
- **Keyboard:** A/D or arrow keys to move, W/Up/Space to jump, J or F to shoot,
  K or G to throw a grenade, Esc or P to pause.

## Code layout

The game is split into modules that build on each other:

| Module | Path | What it does |
|--------|------|--------------|
| Theme | `lib/theme/` | Kente and bead palette, the eight biomes, procedural scenery (acacias, baobabs, giraffes, Kilimanjaro, dunes, waterfalls…) and Kente UI widgets |
| Levels | `lib/levels/` | Levels are stitched together from ASCII *chunks* (`chunks.dart`) and listed in `level_def.dart`. `level_data.dart` parses them and can check that the exit is reachable |
| Engine | `lib/game/` | `AfkenGame` (Flame), tile physics, the player, the four enemy types, projectiles, pickups, cages, effects, parallax backdrop. Tunable numbers live in `config.dart` |
| UI | `lib/ui/`, `lib/screens/` | HUD, touch controls, main menu, safari map, game screen with briefing, pause, victory and defeat panels |
| Progress | `lib/progress.dart` | Unlocks and best scores, stored with `shared_preferences` |

### Adding a level

1. Add any new chunks to `lib/levels/chunks.dart`. Each chunk needs ground at
   row 12 on both edges so it joins its neighbours. Legend: `#` ground,
   `=` platform, `B` crate, `~` water, `^` thorns, `P` player, `e` random
   enemy (or `E`/`S`/`T`/`W` for a specific kind), `?` random pickup,
   `C` caged animal, `X` exit.
2. Add a `LevelDef` to `levels` in `lib/levels/level_def.dart`, choosing a biome,
   a chunk sequence and an enemy mix.
3. Run `flutter test`. The level tests check that every chunk is well formed
   and that the exit can be reached from the start.

## Running

```bash
flutter pub get
```

```bash
flutter run
```

```bash
flutter test
```

Art: the character, tile and icon sprites in `assets/img/` come from the
original project. Scenery, ground tiles, animals and UI patterns are drawn in
code.
