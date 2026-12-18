import 'package:flutter/material.dart';

import '../levels/level_def.dart';
import '../progress.dart';
import '../theme/kente.dart';
import '../theme/palette.dart';
import '../ui/widgets.dart';
import 'game_screen.dart';

/// A scrolling journey across Africa, one card per level.
class LevelSelect extends StatelessWidget {
  const LevelSelect({super.key, required this.progress});

  final Progress progress;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AfricanColors.ebony,
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) => Column(
          children: [
            const KenteStrip(height: 16),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: AfricanColors.kenteGold),
                    ),
                    const OutlinedTitle('SAFARI MAP', size: 26),
                    const Spacer(),
                    const Icon(Icons.star_rounded, color: AfricanColors.kenteGold),
                    const SizedBox(width: 4),
                    Text('${progress.totalStars} / ${levels.length * 3}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                itemCount: levels.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, i) => _LevelCard(def: levels[i], progress: progress),
              ),
            ),
            const KenteStrip(height: 16),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.def, required this.progress});

  final LevelDef def;
  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.isUnlocked(def.number);
    final stars = progress.stars(def.number);
    return AspectRatio(
      aspectRatio: 0.78,
      child: Material(
        color: AfricanColors.kenteBlack,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        elevation: 6,
        child: InkWell(
          onTap: unlocked
              ? () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => GameScreen(def: def, progress: progress)),
                  )
              : null,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: unlocked ? AfricanColors.kenteGold : Colors.white24, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(painter: BiomeScenePainter(def.biome, scroll: def.number * 300.0)),
                      if (!unlocked)
                        Container(
                          color: Colors.black54,
                          child: const Icon(Icons.lock_rounded, color: Colors.white70, size: 42),
                        ),
                      Positioned(
                        left: 8,
                        top: 6,
                        child: OutlinedTitle('${def.number}', size: 30),
                      ),
                    ],
                  ),
                ),
                const BeadStrip(height: 6),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(def.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                        Text(def.biome.name,
                            style: const TextStyle(
                                color: AfricanColors.kenteGold, fontSize: 12, fontWeight: FontWeight.w700)),
                        Text(def.biome.swahili,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 11, fontStyle: FontStyle.italic)),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Text(def.briefing,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.3)),
                        ),
                        Row(
                          children: [
                            Stars(count: stars, size: 18),
                            const Spacer(),
                            if (progress.bestScore(def.number) > 0)
                              Text('${progress.bestScore(def.number)}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
