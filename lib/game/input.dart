import 'package:flutter/services.dart';

enum Control { left, right, jump, shoot, grenade }

/// Which controls are held right now. Fed by both the on-screen touch pad
/// and the keyboard, so the game is playable on phones and desktops.
class ControlState {
  final Set<Control> touch = {};
  final Set<Control> keys = {};

  bool held(Control c) => touch.contains(c) || keys.contains(c);

  bool get left => held(Control.left);
  bool get right => held(Control.right);
  bool get jump => held(Control.jump);
  bool get shoot => held(Control.shoot);
  bool get grenade => held(Control.grenade);

  void reset() {
    touch.clear();
    keys.clear();
  }

  static final _bindings = <LogicalKeyboardKey, Control>{
    LogicalKeyboardKey.arrowLeft: Control.left,
    LogicalKeyboardKey.keyA: Control.left,
    LogicalKeyboardKey.arrowRight: Control.right,
    LogicalKeyboardKey.keyD: Control.right,
    LogicalKeyboardKey.arrowUp: Control.jump,
    LogicalKeyboardKey.keyW: Control.jump,
    LogicalKeyboardKey.space: Control.jump,
    LogicalKeyboardKey.keyJ: Control.shoot,
    LogicalKeyboardKey.keyF: Control.shoot,
    LogicalKeyboardKey.keyK: Control.grenade,
    LogicalKeyboardKey.keyG: Control.grenade,
  };

  /// Applies the set of currently pressed keys.
  void fromKeys(Set<LogicalKeyboardKey> pressed) {
    keys
      ..clear()
      ..addAll(pressed.map((k) => _bindings[k]).whereType<Control>());
  }
}
