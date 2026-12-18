import 'package:flutter/material.dart';

import 'palette.dart';

/// Paints a band of Kente-inspired weave: alternating warp blocks with
/// thin weft stripes, in gold, green, red and black.
class KentePainter extends CustomPainter {
  const KentePainter({this.blockWidth = 18});

  final double blockWidth;

  static const _blocks = [
    AfricanColors.kenteGold,
    AfricanColors.kenteGreen,
    AfricanColors.kenteGold,
    AfricanColors.kenteRed,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    paint.color = AfricanColors.kenteBlack;
    canvas.drawRect(Offset.zero & size, paint);

    final count = (size.width / blockWidth).ceil();
    for (var i = 0; i < count; i++) {
      final x = i * blockWidth;
      final colour = _blocks[i % _blocks.length];
      paint.color = colour;
      canvas.drawRect(
        Rect.fromLTWH(x + 1, size.height * 0.15, blockWidth - 2, size.height * 0.7),
        paint,
      );
      // Weft stripes across each block.
      paint.color = i.isEven ? AfricanColors.kenteBlack : AfricanColors.kenteGreen;
      for (var s = 0; s < 3; s++) {
        final y = size.height * (0.28 + s * 0.2);
        canvas.drawRect(Rect.fromLTWH(x + 1, y, blockWidth - 2, size.height * 0.06), paint);
      }
      // Small diamond motif on the red blocks.
      if (colour == AfricanColors.kenteRed) {
        paint.color = AfricanColors.kenteGold;
        final c = Offset(x + blockWidth / 2, size.height / 2);
        final r = blockWidth * 0.22;
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy - r)
            ..lineTo(c.dx + r, c.dy)
            ..lineTo(c.dx, c.dy + r)
            ..lineTo(c.dx - r, c.dy)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant KentePainter oldDelegate) =>
      oldDelegate.blockWidth != blockWidth;
}

/// Horizontal Kente strip.
class KenteStrip extends StatelessWidget {
  const KenteStrip({super.key, this.height = 14});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: KentePainter(blockWidth: height * 1.3)),
    );
  }
}

/// Maasai-style beaded line of dots.
class BeadStrip extends StatelessWidget {
  const BeadStrip({super.key, this.height = 8});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BeadPainter()),
    );
  }
}

class _BeadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    final paint = Paint();
    var i = 0;
    for (var x = r; x < size.width; x += r * 2.2) {
      paint.color = AfricanColors.beadSequence[i++ % AfricanColors.beadSequence.length];
      canvas.drawCircle(Offset(x, r), r * 0.9, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A panel framed with Kente top and bottom bands, used for dialogs.
class KentePanel extends StatelessWidget {
  const KentePanel({super.key, required this.child, this.width = 420});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: AfricanColors.ebony.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AfricanColors.kenteGold, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 18)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const KenteStrip(height: 14),
          Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 14), child: child),
          const KenteStrip(height: 14),
        ],
      ),
    );
  }
}
