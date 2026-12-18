import 'dart:ui';

import 'package:flame/components.dart';

import '../../levels/tiles.dart';
import '../afken_game.dart';
import '../config.dart';

/// A box that falls, walks and collides with the tile grid.
///
/// [position] is the bottom-centre of the hit box (the feet).
abstract class Body extends PositionComponent with HasGameReference<AfkenGame> {
  Body({required Vector2 hitbox, super.position, super.priority})
      : super(size: hitbox, anchor: Anchor.bottomCenter);

  final Vector2 velocity = Vector2.zero();
  bool onGround = false;
  bool hitWallX = false;
  double gravityScale = 1;

  Rect get hitRect => Rect.fromLTWH(position.x - size.x / 2, position.y - size.y, size.x, size.y);

  Vector2 get centre => Vector2(position.x, position.y - size.y / 2);

  /// Applies gravity and moves with tile collision, X first then Y.
  void integrate(double dt) {
    velocity.y = (velocity.y + Physics.gravity * gravityScale * dt).clamp(-2000, Physics.maxFall);

    hitWallX = false;
    position.x += velocity.x * dt;
    _resolveX();

    onGround = false;
    position.y += velocity.y * dt;
    _resolveY();
  }

  void _resolveX() {
    final r = hitRect;
    final level = game.level;
    final top = (r.top / kTile).floor();
    final bottom = ((r.bottom - 0.01) / kTile).floor();
    if (velocity.x > 0) {
      final col = ((r.right - 0.01) / kTile).floor();
      for (var row = top; row <= bottom; row++) {
        if (level.isSolid(col, row)) {
          position.x = col * kTile - size.x / 2;
          velocity.x = 0;
          hitWallX = true;
          return;
        }
      }
    } else if (velocity.x < 0) {
      final col = (r.left / kTile).floor();
      for (var row = top; row <= bottom; row++) {
        if (level.isSolid(col, row)) {
          position.x = (col + 1) * kTile + size.x / 2;
          velocity.x = 0;
          hitWallX = true;
          return;
        }
      }
    }
  }

  void _resolveY() {
    final r = hitRect;
    final level = game.level;
    final left = (r.left / kTile).floor();
    final right = ((r.right - 0.01) / kTile).floor();
    if (velocity.y >= 0) {
      final row = ((r.bottom - 0.01) / kTile).floor();
      for (var col = left; col <= right; col++) {
        if (level.isSolid(col, row) && row >= 0) {
          position.y = row * kTile;
          velocity.y = 0;
          onGround = true;
          return;
        }
      }
    } else {
      final row = (r.top / kTile).floor();
      for (var col = left; col <= right; col++) {
        if (row >= 0 && level.isSolid(col, row)) {
          position.y = (row + 1) * kTile + size.y;
          velocity.y = 0;
          return;
        }
      }
    }
  }

  /// Whether the feet are in deep water.
  bool get inWater {
    final col = (position.x / kTile).floor();
    final row = ((position.y - 4) / kTile).floor();
    return game.level.at(col, row) == T.water;
  }

  /// Whether the body is touching thorn bushes.
  bool get onThorns {
    final r = hitRect.deflate(4);
    for (final x in [r.left, r.right]) {
      final col = (x / kTile).floor();
      final row = ((r.bottom - 2) / kTile).floor();
      if (game.level.at(col, row) == T.thorns) return true;
    }
    return false;
  }

  bool get fellOut => position.y - size.y > kLevelRows * kTile;

  /// Whether there is ground one step ahead in [direction] (for patrol AI).
  bool groundAhead(int direction) {
    final x = position.x + direction * (size.x / 2 + 4);
    final col = (x / kTile).floor();
    final row = (position.y / kTile).floor();
    final below = game.level.at(col, row);
    return game.level.isSolid(col, row) && below != T.water;
  }

  bool wallAhead(int direction) {
    final x = position.x + direction * (size.x / 2 + 4);
    final col = (x / kTile).floor();
    final row = ((position.y - 4) / kTile).floor();
    return game.level.isSolid(col, row);
  }
}
