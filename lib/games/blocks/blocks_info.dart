import 'package:flutter/material.dart';

import 'blocks_board.dart';
import 'blocks_controls.dart';
import 'blocks_painter.dart';

/// The level, how many rows until the next one, the next shape and the pause button.
class BlocksInfo extends StatelessWidget {
  const BlocksInfo({
    super.key,
    required this.board,
    required this.onPause,
    required this.landscape,
  });

  final BlocksBoard board;
  final VoidCallback onPause;
  final bool landscape;

  @override
  Widget build(BuildContext context) {
    final pause = ControlButton(
      icon: Icons.pause,
      label: 'Pauze',
      onPressed: onPause,
    );
    if (landscape) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            spacing: 16,
            children: [_progress(context), _next(context), pause],
          ),
        ),
      );
    }
    return Row(
      spacing: 12,
      children: [
        _next(context),
        Expanded(child: _progress(context)),
        // Fixed widths keep room for the level text on a narrow phone with a large font.
        SizedBox(width: 96, child: pause),
      ],
    );
  }

  Widget _progress(BuildContext context) {
    final toGo = board.rowsToNextLevel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          'Niveau ${board.level}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        LinearProgressIndicator(
          value: 1 - toGo / BlocksBoard.rowsPerLevel,
          minHeight: 12,
          // The theme's track is dark enough to look like a full bar.
          backgroundColor: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
        ),
        Text(switch (toGo) {
          0 => 'Hoogste niveau',
          1 => 'Nog 1 rij',
          _ => 'Nog $toGo rijen',
        }),
      ],
    );
  }

  Widget _next(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        const SizedBox(
          width: 80,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text('Volgende')),
        ),
        Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: CustomPaint(painter: ShapePainter(board.nextShape)),
        ),
      ],
    );
  }
}
