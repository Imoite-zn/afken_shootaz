import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/biome.dart';
import '../theme/palette.dart';
import '../theme/scenery.dart';

/// Chunky, beaded button used throughout the menus.
class AfricanButton extends StatelessWidget {
  const AfricanButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = true,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final bg = primary ? AfricanColors.kenteGold : AfricanColors.ebony;
    final fg = primary ? AfricanColors.kenteBlack : AfricanColors.kenteGold;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: primary ? AfricanColors.kenteBlack : AfricanColors.kenteGold, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, color: fg, size: 22), const SizedBox(width: 8)],
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                  if (subtitle != null)
                    Text(subtitle!, style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row of three stars, filled up to [count].
class Stars extends StatelessWidget {
  const Stars({super.key, required this.count, this.size = 20});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < count ? Icons.star_rounded : Icons.star_outline_rounded,
            color: i < count ? AfricanColors.kenteGold : Colors.white38,
            size: size,
          ),
      ],
    );
  }
}

/// Caches the scenery of each biome as pictures for menus and level cards.
class BiomePictures {
  BiomePictures._(this.horizon, this.scenery, this.near);

  final ui.Picture horizon;
  final ui.Picture scenery;
  final ui.Picture near;

  static final _cache = <String, BiomePictures>{};

  static BiomePictures of(Biome biome) => _cache.putIfAbsent(biome.id, () {
        final painter = SceneryPainter(biome);
        ui.Picture record(void Function(Canvas) draw) {
          final r = ui.PictureRecorder();
          draw(Canvas(r));
          return r.endRecording();
        }

        return BiomePictures._(
          record(painter.paintHorizon),
          record(painter.paintScenery),
          record(painter.paintNear),
        );
      });
}

/// Paints a biome's sky and layered scenery, panned by [scroll].
class BiomeScenePainter extends CustomPainter {
  BiomeScenePainter(this.biome, {this.scroll = 0, this.time = 0});

  final Biome biome;
  final double scroll;
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final painter = SceneryPainter(biome);
    painter.paintSky(canvas, size, time: time);
    final pics = BiomePictures.of(biome);
    final scale = size.height / painter.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(scale);
    final viewW = size.width / scale;
    void layer(ui.Picture p, double factor, double drop) {
      var x = -((scroll * factor) % painter.width);
      while (x < viewW) {
        canvas.save();
        canvas.translate(x, drop);
        canvas.drawPicture(p);
        canvas.restore();
        x += painter.width - 1;
      }
    }

    layer(pics.horizon, 0.15, 0);
    layer(pics.scenery, 0.4, 20);
    layer(pics.near, 0.8, 0);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BiomeScenePainter oldDelegate) =>
      oldDelegate.scroll != scroll || oldDelegate.biome != biome || oldDelegate.time != time;
}

/// Bold title text with a dark outline, readable over any sky.
class OutlinedTitle extends StatelessWidget {
  const OutlinedTitle(this.text, {super.key, this.size = 40, this.colour = AfricanColors.kenteGold});

  final String text;
  final double size;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: size, fontWeight: FontWeight.w900, letterSpacing: 2, height: 1.05);
    return Stack(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size / 7
              ..color = AfricanColors.kenteBlack,
          ),
        ),
        Text(text, textAlign: TextAlign.center, style: style.copyWith(color: colour)),
      ],
    );
  }
}
