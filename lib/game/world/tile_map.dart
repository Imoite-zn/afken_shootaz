import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../levels/tiles.dart';
import '../afken_game.dart';
import '../art/tileset.dart';

/// Draws only the tile columns that are on screen, plus animated water.
class TileMap extends Component with HasGameReference<AfkenGame> {
  TileMap(this.tileset) : super(priority: 0);

  final Tileset tileset;
  double _time = 0;

  final _paint = Paint()..filterQuality = FilterQuality.none;
  final _edge = Paint()..color = const Color(0x33000000);
  late final _water = Paint()..color = tileset.biome.water.withValues(alpha: 0.85);
  late final _grass = Paint()..colorFilter = ColorFilter.mode(tileset.biome.surface, BlendMode.modulate);
  late final _waterTop = Paint()..color = Color.lerp(tileset.biome.water, const Color(0xFFFFFFFF), 0.45)!;

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final level = game.level;
    final view = game.camera.visibleWorldRect;
    final c0 = max(0, (view.left / kTile).floor() - 1);
    final c1 = min(level.cols - 1, (view.right / kTile).ceil() + 1);

    for (var c = c0; c <= c1; c++) {
      for (var r = 0; r < level.rows; r++) {
        final t = level.grid[r][c];
        if (t == T.empty) continue;
        final x = c * kTile, y = r * kTile;
        final v = (c * 7 + r * 13) % Tileset.variants;
        switch (t) {
          case T.ground:
            final exposed = !level.isSolid(c, r - 1) && level.at(c, r - 1) != T.water;
            canvas.drawImage(exposed ? tileset.top[v] : tileset.fill[v], Offset(x, y), _paint);
            if (level.at(c - 1, r) != T.ground && c > 0) canvas.drawRect(Rect.fromLTWH(x, y, 4, kTile), _edge);
            if (level.at(c + 1, r) != T.ground && c < level.cols - 1) {
              canvas.drawRect(Rect.fromLTWH(x + kTile - 4, y, 4, kTile), _edge);
            }
          case T.platform:
            canvas.drawImage(tileset.platform, Offset(x, y), _paint);
          case T.thorns:
            canvas.drawImage(tileset.thorns, Offset(x, y), _paint);
          case T.crate:
            game.sprites.crate.render(canvas, position: Vector2(x, y), size: Vector2.all(kTile));
          case T.rock:
            game.sprites.rock.render(canvas, position: Vector2(x, y), size: Vector2.all(kTile));
          case T.grass:
            game.sprites.grass.render(
              canvas,
              position: Vector2(x, y),
              size: Vector2.all(kTile),
              overridePaint: _grass,
            );
          case T.water:
            final surface = level.at(c, r - 1) != T.water;
            if (surface) {
              final wave = sin(_time * 3 + c * 0.9) * 3;
              canvas.drawRect(Rect.fromLTWH(x, y + 8 + wave, kTile, kTile - 8 - wave), _water);
              canvas.drawRect(Rect.fromLTWH(x, y + 8 + wave, kTile, 3), _waterTop);
            } else {
              canvas.drawRect(Rect.fromLTWH(x, y, kTile, kTile), _water);
            }
        }
      }
    }
  }
}
