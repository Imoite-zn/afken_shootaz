import 'package:flutter/material.dart';

import '../game/afken_game.dart';
import '../theme/kente.dart';
import '../theme/palette.dart';

/// Health, ammo, grenades, score, rescues and the boss bar.
class Hud extends StatelessWidget {
  const Hud({super.key, required this.game, required this.onPause});

  final AfkenGame game;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<HudState>(
      valueListenable: game.hud,
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HealthBar(value: s.health),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Counter(asset: 'assets/img/icons/bullet.png', value: s.ammo, warn: s.ammo < 5),
                        const SizedBox(width: 12),
                        _Counter(asset: 'assets/img/icons/grenade.png', value: s.grenades),
                      ],
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: _Chip(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${game.def.number}. ${game.def.title}'.toUpperCase(),
                        style: const TextStyle(
                            color: AfricanColors.kenteGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4),
                      ),
                      Text('${s.score}',
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Chip(
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.pets, color: AfricanColors.kenteGold, size: 18),
                        const SizedBox(width: 6),
                        Text('${s.rescued}/${s.cages}', style: _stat),
                        const SizedBox(width: 12),
                        const Icon(Icons.gps_fixed, color: AfricanColors.shukaRed, size: 16),
                        const SizedBox(width: 6),
                        Text('${s.kills}/${s.enemies}', style: _stat),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AfricanColors.ebony.withValues(alpha: 0.8),
                      shape: const CircleBorder(side: BorderSide(color: AfricanColors.kenteGold, width: 2)),
                      child: IconButton(
                        onPressed: onPause,
                        icon: const Icon(Icons.pause, color: AfricanColors.kenteGold),
                        tooltip: 'Pause',
                      ),
                    ),
                  ],
                ),
              ),
              if (s.bossHealth != null)
                Align(
                  alignment: const Alignment(0, 0.55),
                  child: _BossBar(value: s.bossHealth!),
                ),
            ],
          ),
        );
      },
    );
  }

  static const _stat = TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800);
}

class _Chip extends StatelessWidget {
  const _Chip({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: AfricanColors.ebony.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AfricanColors.kenteGold.withValues(alpha: 0.7)),
        ),
        child: child,
      );
}

class _HealthBar extends StatelessWidget {
  const _HealthBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final colour = value > 0.5
        ? AfricanColors.kenteGreen
        : value > 0.25
            ? AfricanColors.kenteGold
            : AfricanColors.kenteRed;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.favorite, color: AfricanColors.shukaRed, size: 22),
        const SizedBox(width: 6),
        Container(
          width: 170,
          height: 18,
          decoration: BoxDecoration(
            border: Border.all(color: AfricanColors.kenteBlack, width: 2),
            borderRadius: BorderRadius.circular(4),
            color: AfricanColors.ebony.withValues(alpha: 0.8),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              FractionallySizedBox(
                widthFactor: value.clamp(0, 1),
                child: Container(color: colour),
              ),
              const Positioned(left: 0, right: 0, bottom: 0, height: 4, child: KenteStrip(height: 4)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.asset, required this.value, this.warn = false});

  final String asset;
  final int value;
  final bool warn;

  @override
  Widget build(BuildContext context) => _Chip(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(asset, width: 14, height: 14, filterQuality: FilterQuality.none),
            const SizedBox(width: 6),
            Text('$value',
                style: TextStyle(
                  color: warn ? AfricanColors.shukaRed : Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                )),
          ],
        ),
      );
}

class _BossBar extends StatelessWidget {
  const _BossBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('THE WARLORD',
            style: TextStyle(
              color: AfricanColors.kenteGold,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              shadows: [Shadow(blurRadius: 4)],
            )),
        const SizedBox(height: 4),
        Container(
          width: 320,
          height: 14,
          decoration: BoxDecoration(
            color: Colors.black54,
            border: Border.all(color: AfricanColors.kenteGold, width: 2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value.clamp(0, 1),
            child: Container(color: AfricanColors.kenteRed),
          ),
        ),
      ],
    );
  }
}
