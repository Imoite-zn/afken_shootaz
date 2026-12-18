import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../theme/biome.dart';
import '../../theme/scenery.dart';
import '../afken_game.dart';

/// Parallax sky, horizon, scenery and foreground grass, plus ambient particles.
/// Lives in the camera backdrop, so it is drawn in screen space.
class Backdrop extends Component with HasGameReference<AfkenGame> {
  Backdrop(this.biome);

  final Biome biome;
  late final SceneryPainter _painter = SceneryPainter(biome);
  late final Image _horizon;
  late final Image _scenery;
  late final Image _near;
  double _time = 0;

  final _ambient = <_Mote>[];
  final _rnd = Random(3);
  final _paint = Paint()..filterQuality = FilterQuality.low;

  @override
  Future<void> onLoad() async {
    _horizon = _layer(_painter.paintHorizon);
    _scenery = _layer(_painter.paintScenery);
    _near = _layer(_painter.paintNear);
    for (var i = 0; i < 40; i++) {
      _ambient.add(_Mote.random(_rnd, biome.ambience));
    }
  }

  Image _layer(void Function(Canvas) draw) {
    final recorder = PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final img = picture.toImageSync(_painter.width.toInt(), _painter.height.toInt());
    picture.dispose();
    return img;
  }

  @override
  void update(double dt) {
    _time += dt;
    for (final m in _ambient) {
      m.update(dt, _rnd, biome.ambience);
    }
  }

  @override
  void render(Canvas canvas) {
    final screen = game.size;
    final zoom = game.camera.viewfinder.zoom;
    final camX = game.camera.viewfinder.position.x;

    _painter.paintSky(canvas, Size(screen.x, screen.y), time: _time);

    canvas.save();
    canvas.scale(zoom);
    final viewW = screen.x / zoom;
    _drawLayer(canvas, _horizon, camX * 0.08, viewW, 0);
    _drawLayer(canvas, _scenery, camX * 0.25, viewW, 20);
    _drawLayer(canvas, _near, camX * 0.5, viewW, 0);
    canvas.restore();

    // Ambient motes in screen space.
    final p = Paint();
    for (final m in _ambient) {
      p.color = m.colour;
      final pos = Offset(m.x * screen.x, m.y * screen.y);
      if (biome.ambience == Ambience.leaves) {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(m.spin);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: m.size * 2.4, height: m.size), p);
        canvas.restore();
      } else {
        canvas.drawCircle(pos, m.size * zoom * 0.6, p);
      }
    }

    if (biome.night) {
      // Darken the world edges a touch for a night-time feel.
      canvas.drawRect(
        Offset.zero & Size(screen.x, screen.y),
        Paint()..color = const Color(0x22000020),
      );
    }
  }

  void _drawLayer(Canvas canvas, Image img, double offset, double viewW, double drop) {
    final w = img.width.toDouble();
    var x = -(offset % w);
    while (x < viewW) {
      canvas.drawImage(img, Offset(x, drop), _paint);
      x += w - 1;
    }
  }
}

/// A floating particle of dust, sand, snow, leaves, fireflies, mist or embers.
class _Mote {
  _Mote(this.x, this.y, this.vx, this.vy, this.size, this.colour, this.spin);

  factory _Mote.random(Random r, Ambience a) {
    final (vx, vy, size, colour) = switch (a) {
      Ambience.dust => (0.01 + r.nextDouble() * 0.02, -0.004, 1.5, const Color(0x66F3D9A4)),
      Ambience.sand => (0.06 + r.nextDouble() * 0.06, 0.004, 1.3, const Color(0x88F6DFA8)),
      Ambience.fireflies => (0.004, -0.004, 1.8, const Color(0xDDE6FF7A)),
      Ambience.leaves => (0.01, 0.03 + r.nextDouble() * 0.02, 3.5, const Color(0xCC4E8C3A)),
      Ambience.mist => (0.02, -0.01, 6.0, const Color(0x22FFFFFF)),
      Ambience.snow => (0.01, 0.05 + r.nextDouble() * 0.04, 1.8, const Color(0xDDFFFFFF)),
      Ambience.embers => (0.006, -0.04 - r.nextDouble() * 0.03, 1.4, const Color(0xDDFF8A3D)),
    };
    return _Mote(r.nextDouble(), r.nextDouble(), vx, vy, size * (0.6 + r.nextDouble()), colour, r.nextDouble() * 6);
  }

  double x, y;
  final double vx, vy, size;
  final Color colour;
  double spin;
  double _t = 0;

  void update(double dt, Random r, Ambience a) {
    _t += dt;
    x += vx * dt + sin(_t * 1.3 + spin) * 0.0006;
    y += vy * dt + (a == Ambience.fireflies ? cos(_t * 2 + spin) * 0.0008 : 0);
    spin += dt * 2;
    if (x > 1.05) x -= 1.1;
    if (x < -0.05) x += 1.1;
    if (y > 1.05) y -= 1.1;
    if (y < -0.05) y += 1.1;
  }
}
