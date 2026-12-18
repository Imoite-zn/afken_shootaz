import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/afken_game.dart';
import '../levels/level_def.dart';
import '../progress.dart';
import '../theme/kente.dart';
import '../theme/palette.dart';
import '../ui/hud.dart';
import '../ui/touch_controls.dart';
import '../ui/widgets.dart';

/// Hosts one level: the Flame game, the HUD, touch controls and the
/// briefing / pause / victory / defeat panels.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.def, required this.progress});

  final LevelDef def;
  final Progress progress;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final AfkenGame game = AfkenGame(def: widget.def)..hold = true;
  bool _briefing = true;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    game.phase.addListener(_onPhase);
  }

  void _onPhase() {
    final phase = game.phase.value;
    if (phase == GamePhase.won && !_saved) {
      _saved = true;
      final r = game.result!;
      widget.progress.recordWin(widget.def.number, stars: r.stars, score: r.score);
    }
    setState(() {});
  }

  void _start() {
    // The world stays frozen until the player has read the briefing.
    setState(() => _briefing = false);
    game.hold = false;
  }

  void _goTo(LevelDef def) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => GameScreen(def: def, progress: widget.progress),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phase = game.phase.value;
    final next = widget.def.number < levels.length ? levels[widget.def.number] : null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameWidget(game: game, autofocus: true),
          if (phase != GamePhase.loading) ...[
            Hud(game: game, onPause: game.pause),
            if (phase == GamePhase.playing && !_briefing)
              Align(alignment: Alignment.bottomCenter, child: TouchControls(input: game.input)),
          ],
          if (phase == GamePhase.loading) const Center(child: CircularProgressIndicator(color: AfricanColors.kenteGold)),
          if (phase == GamePhase.playing && _briefing) _Briefing(def: widget.def, onStart: _start),
          if (phase == GamePhase.paused)
            _Panel(
              title: 'PUMZIKA',
              subtitle: 'Paused',
              actions: [
                AfricanButton(label: 'RESUME', icon: Icons.play_arrow_rounded, onPressed: game.resume),
                AfricanButton(
                    label: 'RESTART', icon: Icons.replay_rounded, primary: false, onPressed: () => _goTo(widget.def)),
                AfricanButton(
                    label: 'MAP', icon: Icons.map_rounded, primary: false, onPressed: () => Navigator.pop(context)),
              ],
            ),
          if (phase == GamePhase.lost)
            _Panel(
              title: 'UMEANGUKA',
              subtitle: 'You have fallen — the herds still need you',
              actions: [
                AfricanButton(label: 'TRY AGAIN', icon: Icons.replay_rounded, onPressed: () => _goTo(widget.def)),
                AfricanButton(
                    label: 'MAP', icon: Icons.map_rounded, primary: false, onPressed: () => Navigator.pop(context)),
              ],
            ),
          if (phase == GamePhase.won) _Victory(game: game, next: next, onNext: _goTo, onReplay: () => _goTo(widget.def)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    game.phase.removeListener(_onPhase);
    super.dispose();
  }
}

class _Briefing extends StatelessWidget {
  const _Briefing({required this.def, required this.onStart});

  final LevelDef def;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black45,
      alignment: Alignment.center,
      child: SingleChildScrollView(
        child: KentePanel(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('LEVEL ${def.number} · ${def.biome.name.toUpperCase()}',
                  style: const TextStyle(
                      color: AfricanColors.kenteGold, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 12)),
              const SizedBox(height: 4),
              OutlinedTitle(def.title, size: 30, colour: AfricanColors.ivoryCream),
              Text(def.biome.swahili,
                  style: const TextStyle(color: Colors.white60, fontStyle: FontStyle.italic, fontSize: 12)),
              const SizedBox(height: 10),
              Text(def.briefing,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AfricanColors.ivoryCream, fontSize: 14, height: 1.4)),
              const SizedBox(height: 16),
              AfricanButton(label: 'ANZA!', subtitle: 'Begin', icon: Icons.play_arrow_rounded, onPressed: onStart),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.subtitle, required this.actions, this.body});

  final String title;
  final String subtitle;
  final Widget? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      child: SingleChildScrollView(
        child: KentePanel(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedTitle(title, size: 34),
              Text(subtitle, style: const TextStyle(color: AfricanColors.ivoryCream, fontSize: 13)),
              if (body != null) ...[const SizedBox(height: 12), body!],
              const SizedBox(height: 16),
              Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: actions),
            ],
          ),
        ),
      ),
    );
  }
}

class _Victory extends StatelessWidget {
  const _Victory({required this.game, required this.next, required this.onNext, required this.onReplay});

  final AfkenGame game;
  final LevelDef? next;
  final void Function(LevelDef) onNext;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final r = game.result!;
    final last = next == null;
    const label = TextStyle(color: Colors.white70, fontSize: 13);
    const value = TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800);
    Widget row(IconData icon, String name, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Icon(icon, size: 16, color: AfricanColors.kenteGold),
            const SizedBox(width: 8),
            Text(name, style: label),
            const Spacer(),
            Text(v, style: value),
          ]),
        );
    final mins = r.seconds ~/ 60;
    final secs = (r.seconds % 60).floor().toString().padLeft(2, '0');

    return _Panel(
      title: last ? 'UHURU!' : 'USHINDI!',
      subtitle: last ? 'Freedom — the land is safe. Asante, ranger.' : 'Victory',
      body: Column(
        children: [
          Stars(count: r.stars, size: 40),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: Column(children: [
              row(Icons.pets, 'Animals freed', '${r.rescued} / ${r.cages}'),
              row(Icons.gps_fixed, 'Poachers stopped', '${r.kills} / ${r.enemies}'),
              row(Icons.timer_outlined, 'Time', '$mins:$secs'),
              const Divider(color: Colors.white24),
              row(Icons.emoji_events_rounded, 'Score', '${r.score}'),
            ]),
          ),
        ],
      ),
      actions: [
        if (!last) AfricanButton(label: 'NEXT', icon: Icons.arrow_forward_rounded, onPressed: () => onNext(next!)),
        AfricanButton(label: 'REPLAY', icon: Icons.replay_rounded, primary: last, onPressed: onReplay),
        AfricanButton(label: 'MAP', icon: Icons.map_rounded, primary: false, onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}
