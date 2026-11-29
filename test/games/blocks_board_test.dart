import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_playroom/games/blocks/blocks_board.dart';

/// Lets one piece fall until it lands.
void _land(BlocksBoard board) {
  while (!board.tick()) {}
}

/// Pieces that fall where they appear pile up in the middle columns while the
/// outer ones stay empty, so no row is ever cleared and the board fills up.
void _fillUp(BlocksBoard board) {
  while (!board.full) {
    _land(board);
  }
}

void main() {
  test('a piece stops at the walls', () {
    final board = BlocksBoard(Random(1));
    for (var i = 0; i < 10; i++) {
      board.left();
    }
    expect(board.piece.map((c) => c.$1).reduce(min), 0);

    for (var i = 0; i < 10; i++) {
      board.right();
    }
    expect(board.piece.map((c) => c.$1).reduce(max), BlocksBoard.columns - 1);
  });

  test('a piece falls one row per tick and lands on the bottom', () {
    final board = BlocksBoard(Random(1));
    final ghost = board.ghost;
    expect(ghost.map((c) => c.$2).reduce(max), BlocksBoard.rows - 1);

    expect(board.tick(), isFalse);
    expect(board.piece.map((c) => c.$2).reduce(min), 1);

    _land(board);
    for (final (x, y) in ghost) {
      expect(board.grid[y][x], isNotNull);
    }
  });

  test('the next shape is the one that comes', () {
    final board = BlocksBoard(Random(1));
    final next = board.nextShape;
    _land(board);
    expect(board.shape, next);
  });

  test('a full row waits for its animation, then disappears and counts', () {
    final board = BlocksBoard(Random(1));
    board.grid.last.fillRange(0, BlocksBoard.columns, 0);
    board.grid.last[3] = board.grid.last[4] = null;
    board
      ..shape = 1
      ..piece = [(3, BlocksBoard.rows - 1), (4, BlocksBoard.rows - 1)];

    expect(board.tick(), isTrue);
    expect(board.clearing, [BlocksBoard.rows - 1]);
    final piece = board.piece;
    board
      ..left()
      ..tick();
    expect(board.piece, piece);

    board.finishClearing();
    expect(board.clearing, isEmpty);
    expect(board.lines, 1);
    expect(board.grid.last.every((color) => color == null), isTrue);
  });

  test('every five rows the level goes up and the pieces fall faster', () {
    final board = BlocksBoard(Random(1));
    final slow = board.tickInterval;
    expect(board.rowsToNextLevel, 5);

    board.lines = 7;
    expect(board.level, 2);
    expect(board.rowsToNextLevel, 3);
    expect(board.tickInterval, lessThan(slow));

    board.lines = 100;
    expect(board.level, BlocksBoard.maxLevel);
    expect(board.rowsToNextLevel, 0);
  });

  test('a piece turns, unless something is in the way', () {
    final board = BlocksBoard(Random(1))
      ..shape = 2
      ..piece = [(0, 5), (1, 5), (2, 5)]
      ..rotate();
    expect(board.piece, [(1, 4), (1, 5), (1, 6)]);

    board
      ..piece = [(0, 5), (1, 5), (2, 5)]
      ..grid[4][1] = 0
      ..rotate();
    expect(board.piece, [(0, 5), (1, 5), (2, 5)]);
  });

  test(
    'a full board stops the game until it starts over at the same level',
    () {
      final board = BlocksBoard(Random(1))..lines = 7;
      _fillUp(board);
      final piece = board.piece;
      expect(board.tick(), isFalse);
      expect(board.piece, piece);

      board.startOver();
      expect(board.full, isFalse);
      expect(board.level, 2);
      expect(board.grid.every((row) => row.every((c) => c == null)), isTrue);
    },
  );
}
