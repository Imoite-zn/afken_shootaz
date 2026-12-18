import 'package:flutter/material.dart';

import '../progress.dart';
import '../theme/biome.dart';
import '../theme/kente.dart';
import '../theme/palette.dart';
import '../ui/widgets.dart';
import 'level_select.dart';

/// Title screen over a slowly panning Maasai Mara sunrise.
class MainMenu extends StatefulWidget {
  const MainMenu({super.key, required this.progress});

  final Progress progress;

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> with SingleTickerProviderStateMixin {
  late final _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 120))..repeat();

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AfricanColors.kenteBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _ticker,
            builder: (context, _) => CustomPaint(
              painter: BiomeScenePainter(
                Biome.savannaDawn,
                scroll: _ticker.value * 6000,
                time: _ticker.value * 120,
              ),
            ),
          ),
          const Align(alignment: Alignment.topCenter, child: KenteStrip(height: 18)),
          const Align(alignment: Alignment.bottomCenter, child: KenteStrip(height: 18)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const OutlinedTitle('AFKEN SHOOTAZ', size: 52),
                    const SizedBox(height: 4),
                    const OutlinedTitle('Rangers of the Savanna', size: 18, colour: AfricanColors.ivoryCream),
                    const SizedBox(height: 6),
                    const SizedBox(width: 300, child: BeadStrip(height: 8)),
                    const SizedBox(height: 22),
                    AfricanButton(
                      label: 'ANZA',
                      subtitle: 'Start the journey',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => LevelSelect(progress: widget.progress)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AfricanButton(
                      label: 'HOW TO PLAY',
                      icon: Icons.menu_book_rounded,
                      primary: false,
                      onPressed: () => showDialog<void>(context: context, builder: (_) => const _HowToPlay()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToPlay extends StatelessWidget {
  const _HowToPlay();

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(color: AfricanColors.ivoryCream, fontSize: 13, height: 1.35);
    const head = TextStyle(color: AfricanColors.kenteGold, fontWeight: FontWeight.w900, fontSize: 14);
    return Dialog(
      backgroundColor: Colors.transparent,
      child: KentePanel(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('THE MISSION', style: head),
            const SizedBox(height: 4),
            const Text(
              'You are a wildlife ranger. Poachers are trapping animals across Africa — '
              'from the Maasai Mara to the slopes of Kilimanjaro. Free every caged animal, '
              'stop the poachers and reach the ranger post at the end of each level.',
              style: body,
            ),
            const SizedBox(height: 10),
            const Text('STARS', style: head),
            const SizedBox(height: 4),
            const Text('★ Reach the post   ★ Free every animal   ★ Defeat every poacher', style: body),
            const SizedBox(height: 10),
            const Text('CONTROLS', style: head),
            const SizedBox(height: 4),
            const Text(
              'Touch: arrows to move, JUMP, SHOOT and GRENADE buttons.\n'
              'Keyboard: A/D or arrows to move, W/Space to jump, J or F to shoot, '
              'K or G for a grenade, Esc to pause.',
              style: body,
            ),
            const SizedBox(height: 10),
            const Text('WATCH OUT FOR', style: head),
            const SizedBox(height: 4),
            const Text(
              'Snipers paint you with a red laser before firing. Brutes charge. '
              'Deep water and thorn bushes hurt. Grenades blast crates apart.',
              style: body,
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: AfricanButton(label: 'SAWA', subtitle: 'Got it', onPressed: () => Navigator.pop(context)),
            ),
          ],
        ),
      ),
    );
  }
}
