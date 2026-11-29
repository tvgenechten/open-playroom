import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_playroom/games/blocks/blocks_board.dart';

/// Drops pieces where they spawn until the board is full; the middle columns
/// fill up while the outer ones stay empty, so no row is ever cleared.
void _fillUp(BlocksBoard board) {
  while (!board.full) {
    board.drop();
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

  test('drop settles the piece at the bottom and brings a new one', () {
    final board = BlocksBoard(Random(1))..drop();
    expect(board.grid.last.any((color) => color != null), isTrue);
    expect(board.piece.any((c) => c.$2 == 0), isTrue);
  });

  test('a full row disappears and is counted', () {
    final board = BlocksBoard(Random(1));
    board.grid.last.fillRange(0, BlocksBoard.columns, 0);
    board.grid.last[3] = board.grid.last[4] = null;
    board
      ..shape = 1
      ..piece = [(3, BlocksBoard.rows - 1), (4, BlocksBoard.rows - 1)]
      ..tick();
    expect(board.lines, 1);
    expect(board.grid.last.every((color) => color == null), isTrue);
  });

  test('every five rows the level goes up and the pieces fall faster', () {
    final board = BlocksBoard(Random(1));
    final slow = board.tickInterval;
    board.lines = 5;
    expect(board.level, 2);
    expect(board.tickInterval, lessThan(slow));

    board.lines = 100;
    expect(board.level, BlocksBoard.maxLevel);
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
      board.tick();
      expect(board.piece, piece);

      board.startOver();
      expect(board.full, isFalse);
      expect(board.level, 2);
      expect(board.grid.every((row) => row.every((c) => c == null)), isTrue);
    },
  );
}
