import 'dart:async';

import 'package:flutter/material.dart';

import 'blocks_board.dart';

/// A big button with an icon and a Dutch word under it.
class ControlButton extends StatelessWidget {
  const ControlButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40),
          // Narrow phones with a large font: shrink the word rather than overflow.
          FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        ],
      ),
    );
  }
}

/// Left, turn, down and right. Holding "Omlaag" lets the piece fall fast until it lands.
class BlocksControls extends StatefulWidget {
  const BlocksControls({
    super.key,
    required this.board,
    required this.onMove,
    required this.onDown,
    required this.landscape,
  });

  final BlocksBoard board;
  final void Function(void Function() move) onMove;

  /// Moves the piece one row down; returns true when it landed.
  final bool Function() onDown;
  final bool landscape;

  @override
  State<BlocksControls> createState() => _BlocksControlsState();
}

class _BlocksControlsState extends State<BlocksControls> {
  Timer? _fastFall;

  @override
  void dispose() {
    _fastFall?.cancel();
    super.dispose();
  }

  void _hold() {
    // Wait a moment first, so a normal tap moves just one row.
    _fastFall = Timer(const Duration(milliseconds: 300), () {
      _fastFall = Timer.periodic(const Duration(milliseconds: 80), (_) {
        if (widget.onDown()) _release();
      });
    });
  }

  void _release() {
    _fastFall?.cancel();
    _fastFall = null;
  }

  @override
  Widget build(BuildContext context) {
    final board = widget.board;
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        Expanded(
          child: ControlButton(icon: icon, label: label, onPressed: onPressed),
        );
    final left = button(
      Icons.arrow_back,
      'Links',
      () => widget.onMove(board.left),
    );
    final rotate = button(
      Icons.rotate_right,
      'Draai',
      () => widget.onMove(board.rotate),
    );
    final right = button(
      Icons.arrow_forward,
      'Rechts',
      () => widget.onMove(board.right),
    );
    final down = Expanded(
      child: Listener(
        onPointerDown: (_) => _hold(),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: ControlButton(
          icon: Icons.arrow_downward,
          label: 'Omlaag',
          onPressed: widget.onDown,
        ),
      ),
    );

    if (!widget.landscape) {
      return Row(spacing: 8, children: [left, rotate, down, right]);
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Row(spacing: 8, children: [left, right]),
        Row(spacing: 8, children: [rotate, down]),
      ],
    );
  }
}
