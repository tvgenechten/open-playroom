import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'blocks_board.dart';
import 'blocks_controls.dart';
import 'blocks_info.dart';
import 'blocks_painter.dart';

class BlocksGame extends StatefulWidget {
  const BlocksGame({super.key});

  @override
  State<BlocksGame> createState() => _BlocksGameState();
}

class _BlocksGameState extends State<BlocksGame>
    with SingleTickerProviderStateMixin {
  final _board = BlocksBoard();
  late final _clearing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  )..addStatusListener(_onCleared);
  Timer? _timer;
  var _paused = false;
  var _levelUp = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clearing.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_board.tickInterval, (_) => _fall());
  }

  /// Moves the piece one row down; returns true when it landed.
  bool _fall() {
    final landed = _board.tick();
    setState(() {});
    if (landed) {
      HapticFeedback.lightImpact();
      if (_board.clearing.isNotEmpty) _clearing.forward(from: 0);
    }
    return landed;
  }

  void _onCleared(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final level = _board.level;
    setState(_board.finishClearing);
    if (_board.level == level) return;
    // A moment of rest: the next level starts when the player is ready.
    _timer?.cancel();
    setState(() => _levelUp = true);
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _paused = true);
  }

  void _resume() {
    _startTimer();
    setState(() => _paused = _levelUp = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_board.full) {
      return _message(
        'Het bord is vol',
        'Je blijft op niveau ${_board.level}.',
        'Verder',
        () => setState(_board.startOver),
      );
    }
    if (_levelUp) {
      return _message(
        'Goed zo! Niveau ${_board.level}',
        'Er komen nieuwe vormen bij en ze vallen iets sneller.',
        'Verder',
        _resume,
      );
    }
    if (_paused) {
      return _message('Gepauzeerd', null, 'Verder spelen', _resume);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final landscape = constraints.maxWidth > constraints.maxHeight;
        final info = BlocksInfo(
          board: _board,
          onPause: _pause,
          landscape: landscape,
        );
        final controls = BlocksControls(
          board: _board,
          onMove: setState,
          onDown: _fall,
          landscape: landscape,
        );
        return Padding(
          padding: const EdgeInsets.all(16),
          child: landscape
              ? Row(
                  spacing: 16,
                  children: [
                    Expanded(flex: 2, child: info),
                    _field(),
                    Expanded(flex: 3, child: controls),
                  ],
                )
              : Column(
                  spacing: 16,
                  children: [
                    info,
                    Expanded(child: Center(child: _field())),
                    controls,
                  ],
                ),
        );
      },
    );
  }

  Widget _field() {
    return AspectRatio(
      aspectRatio: BlocksBoard.columns / BlocksBoard.rows,
      child: Semantics(
        label: 'Speelveld, tik om het blok te draaien',
        child: GestureDetector(
          onTap: () => setState(_board.rotate),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomPaint(
              painter: BoardPainter(
                _board,
                _clearing,
                Theme.of(context).colorScheme,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }

  Widget _message(
    String title,
    String? detail,
    String button,
    VoidCallback onPressed,
  ) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 24,
          children: [
            Text(
              title,
              style: text.headlineMedium,
              textAlign: TextAlign.center,
            ),
            if (detail != null)
              Text(detail, style: text.bodyLarge, textAlign: TextAlign.center),
            FilledButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.play_arrow, size: 32),
              label: Text(button),
            ),
          ],
        ),
      ),
    );
  }
}
