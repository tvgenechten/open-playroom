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

/// Draws one square as a little block: a light top-left edge and a dark bottom-right edge.
void _paintSquare(Canvas canvas, Rect square, Color color) {
  final block = square.deflate(square.width * 0.04);
  final edge = block.width * 0.14;
  canvas
    ..drawRect(block, Paint()..color = Color.lerp(color, Colors.black, 0.35)!)
    ..drawRect(
      Rect.fromLTRB(
        block.left,
        block.top,
        block.right - edge,
        block.bottom - edge,
      ),
      Paint()..color = Color.lerp(color, Colors.white, 0.45)!,
    )
    ..drawRect(block.deflate(edge), Paint()..color = color);
}

class BoardPainter extends CustomPainter {
  BoardPainter(this.board, this.clearing, this.colors)
    : super(repaint: clearing);

  final BlocksBoard board;

  /// Runs from 0 to 1 while the full rows disappear.
  final Animation<double> clearing;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / BlocksBoard.columns;
    Rect square(int x, int y) => Rect.fromLTWH(x * cell, y * cell, cell, cell);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colors.surfaceContainerHighest,
    );
    final line = Paint()..color = colors.outlineVariant.withValues(alpha: 0.4);
    for (var x = 1; x < BlocksBoard.columns; x++) {
      canvas.drawLine(Offset(x * cell, 0), Offset(x * cell, size.height), line);
    }
    for (var y = 1; y < BlocksBoard.rows; y++) {
      canvas.drawLine(Offset(0, y * cell), Offset(size.width, y * cell), line);
    }

    final ghost = Paint()
      ..color = _colors[board.shape]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final (x, y) in board.ghost) {
      canvas.drawRect(square(x, y).deflate(cell * 0.12), ghost);
    }

    for (var y = 0; y < BlocksBoard.rows; y++) {
      for (var x = 0; x < BlocksBoard.columns; x++) {
        final shape = board.colorAt(x, y);
        if (shape == null) continue;
        if (board.clearing.contains(y)) {
          _paintClearing(canvas, square(x, y), _colors[shape]);
        } else {
          _paintSquare(canvas, square(x, y), _colors[shape]);
        }
      }
    }
  }

  /// First the square lights up white, then it shrinks away.
  void _paintClearing(Canvas canvas, Rect square, Color color) {
    final t = clearing.value;
    if (t < 0.5) {
      _paintSquare(canvas, square, Color.lerp(color, Colors.white, t * 2)!);
    } else {
      final scale = 2 - t * 2;
      _paintSquare(
        canvas,
        Rect.fromCenter(
          center: square.center,
          width: square.width * scale,
          height: square.height * scale,
        ),
        Colors.white,
      );
    }
  }

  // The board changes in place, so there is nothing to compare against.
  @override
  bool shouldRepaint(BoardPainter oldDelegate) => true;
}

/// Draws one shape, centred, for the "Volgende" box.
class ShapePainter extends CustomPainter {
  ShapePainter(this.shape);

  final int shape;

  @override
  void paint(Canvas canvas, Size size) {
    final cells = BlocksBoard.cellsOf(shape);
    final width = cells.map((c) => c.$1).reduce((a, b) => a > b ? a : b) + 1;
    final height = cells.map((c) => c.$2).reduce((a, b) => a > b ? a : b) + 1;
    final cell = size.shortestSide / 4;
    final origin = Offset(
      (size.width - width * cell) / 2,
      (size.height - height * cell) / 2,
    );
    for (final (x, y) in cells) {
      _paintSquare(
        canvas,
        (origin + Offset(x * cell, y * cell)) & Size.square(cell),
        _colors[shape],
      );
    }
  }

  @override
  bool shouldRepaint(ShapePainter oldDelegate) => oldDelegate.shape != shape;
}
