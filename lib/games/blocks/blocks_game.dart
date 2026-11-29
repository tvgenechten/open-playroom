import 'dart:async';

import 'package:flutter/material.dart';

import 'blocks_board.dart';

/// One colour per shape, in the order of the shapes in [BlocksBoard].
const _colors = [
  Colors.orange,
  Colors.blue,
  Colors.green,
  Colors.purple,
  Colors.red,
  Colors.teal,
  Colors.indigo,
  Colors.pink,
  Colors.brown,
  Colors.cyan,
];

class BlocksGame extends StatefulWidget {
  const BlocksGame({super.key});

  @override
  State<BlocksGame> createState() => _BlocksGameState();
}

class _BlocksGameState extends State<BlocksGame> {
  final _board = BlocksBoard();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_board.tickInterval, (_) => _play(_board.tick));
  }

  /// Runs a move, and lets the pieces fall faster when it raised the level.
  void _play(void Function() move) {
    final level = _board.level;
    setState(move);
    if (_board.level != level) _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (_board.full) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Het bord is vol',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => setState(_board.startOver),
              icon: const Icon(Icons.play_arrow, size: 32),
              label: const Text('Verder'),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Buttons under the board in portrait, beside it in landscape.
        final landscape = constraints.maxWidth > constraints.maxHeight;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Flex(
            direction: landscape ? Axis.horizontal : Axis.vertical,
            children: [
              Expanded(child: _field()),
              const SizedBox(width: 16, height: 16),
              Flex(
                direction: landscape ? Axis.vertical : Axis.horizontal,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _button(Icons.arrow_back, 'Naar links', _board.left),
                  _button(Icons.rotate_right, 'Draaien', _board.rotate),
                  _button(Icons.arrow_forward, 'Naar rechts', _board.right),
                  _button(Icons.arrow_downward, 'Laten vallen', _board.drop),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _field() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text('Niveau ${_board.level}', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: BlocksBoard.columns / BlocksBoard.rows,
              child: Semantics(
                label: 'Speelveld',
                child: CustomPaint(
                  painter: _BoardPainter(
                    _board,
                    theme.colorScheme.surfaceContainerHighest,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _button(IconData icon, String label, void Function() move) {
    return FilledButton(
      onPressed: () => _play(move),
      child: Icon(icon, size: 40, semanticLabel: label),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.board, this.background);

  final BlocksBoard board;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / BlocksBoard.columns;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      Paint()..color = background,
    );
    for (var y = 0; y < BlocksBoard.rows; y++) {
      for (var x = 0; x < BlocksBoard.columns; x++) {
        final color = board.colorAt(x, y);
        if (color == null) continue;
        final square = Rect.fromLTWH(x * cell, y * cell, cell, cell);
        canvas.drawRRect(
          RRect.fromRectAndRadius(square.deflate(2), const Radius.circular(6)),
          Paint()..color = _colors[color],
        );
      }
    }
  }

  // The board changes in place, so there is nothing to compare against.
  @override
  bool shouldRepaint(_BoardPainter oldDelegate) => true;
}
