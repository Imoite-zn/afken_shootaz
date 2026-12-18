import 'package:flutter/material.dart';

import '../game/input.dart';
import '../theme/palette.dart';

/// On-screen buttons for phones: move on the left, actions on the right.
/// Each button tracks its own pointers, so several can be held at once.
class TouchControls extends StatelessWidget {
  const TouchControls({super.key, required this.input});

  final ControlState input;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _PadButton(input: input, control: Control.left, icon: Icons.arrow_back_rounded),
          const SizedBox(width: 14),
          _PadButton(input: input, control: Control.right, icon: Icons.arrow_forward_rounded),
          const Spacer(),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PadButton(
                input: input,
                control: Control.grenade,
                icon: Icons.brightness_7_rounded,
                size: 56,
                colour: AfricanColors.kenteGreen,
                label: 'GRENADE',
              ),
              const SizedBox(height: 10),
              _PadButton(
                input: input,
                control: Control.shoot,
                icon: Icons.my_location_rounded,
                colour: AfricanColors.kenteRed,
                label: 'SHOOT',
              ),
            ],
          ),
          const SizedBox(width: 14),
          _PadButton(
            input: input,
            control: Control.jump,
            icon: Icons.keyboard_double_arrow_up_rounded,
            size: 84,
            colour: AfricanColors.kenteGold,
            label: 'JUMP',
          ),
        ],
      ),
    );
  }
}

class _PadButton extends StatefulWidget {
  const _PadButton({
    required this.input,
    required this.control,
    required this.icon,
    this.size = 72,
    this.colour = AfricanColors.ivoryCream,
    this.label,
  });

  final ControlState input;
  final Control control;
  final IconData icon;
  final double size;
  final Color colour;
  final String? label;

  @override
  State<_PadButton> createState() => _PadButtonState();
}

class _PadButtonState extends State<_PadButton> {
  final _pointers = <int>{};

  void _update() {
    if (_pointers.isEmpty) {
      widget.input.touch.remove(widget.control);
    } else {
      widget.input.touch.add(widget.control);
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.input.touch.remove(widget.control);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointers.isNotEmpty;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _pointers.add(e.pointer);
        _update();
      },
      onPointerUp: (e) {
        _pointers.remove(e.pointer);
        _update();
      },
      onPointerCancel: (e) {
        _pointers.remove(e.pointer);
        _update();
      },
      child: AnimatedScale(
        scale: pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (pressed ? widget.colour : AfricanColors.ebony).withValues(alpha: pressed ? 0.7 : 0.45),
            border: Border.all(color: widget.colour.withValues(alpha: 0.85), width: 3),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon,
                  color: pressed ? AfricanColors.kenteBlack : widget.colour, size: widget.size * 0.42),
              if (widget.label != null && widget.size >= 70)
                Text(widget.label!,
                    style: TextStyle(
                      color: pressed ? AfricanColors.kenteBlack : widget.colour,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
