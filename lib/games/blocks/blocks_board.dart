import 'dart:math';

/// A square on the board: (column, row), row 0 at the top.
typedef Cell = (int, int);

/// Every shape, in the order the levels unlock them. The second cell is the one a shape turns around.
const _shapes = <List<Cell>>[
  [(0, 0), (1, 0), (0, 1), (1, 1)], // square
  [(0, 0), (1, 0)], // line of 2
  [(0, 0), (1, 0), (2, 0)], // line of 3
  [(0, 0), (0, 1), (1, 1)], // corner
  [(0, 0), (1, 0), (2, 0), (3, 0)], // line of 4
  [(0, 0), (1, 1), (0, 1), (2, 1)], // J
  [(2, 0), (1, 1), (0, 1), (2, 1)], // L
  [(1, 0), (1, 1), (0, 1), (2, 1)], // T
  [(1, 0), (1, 1), (2, 0), (0, 1)], // S
  [(0, 0), (1, 0), (1, 1), (2, 1)], // Z
];

/// How many of [_shapes] each level uses: level 1 only has the small, easy ones.
const _shapesPerLevel = [4, 5, 7, 8, 10];

/// The rules of Blokken, apart from any widget.
///
/// A falling piece can be moved, turned and dropped. Full rows disappear, and every
/// five rows the level goes up: the pieces fall a bit faster and new shapes appear.
/// A full board is not a loss: [startOver] empties it and keeps the level.
class BlocksBoard {
  BlocksBoard([Random? random]) : _random = random ?? Random() {
    _spawn();
  }

  static const columns = 8;
  static const rows = 12;
  static const maxLevel = 5;

  final Random _random;

  /// The colour (shape number) of every settled square, or null where it is empty.
  final grid = List.generate(rows, (_) => List<int?>.filled(columns, null));
  var lines = 0;
  var full = false;
  late int shape;
  late List<Cell> piece;

  int get level => min(maxLevel, 1 + lines ~/ 5);

  Duration get tickInterval => Duration(milliseconds: 1500 - 200 * (level - 1));

  int? colorAt(int x, int y) => piece.contains((x, y)) ? shape : grid[y][x];

  void left() => _tryMove(-1, 0);

  void right() => _tryMove(1, 0);

  void rotate() {
    if (shape == 0) return; // a square looks the same turned
    final (px, py) = piece[1];
    _tryPlace([for (final (x, y) in piece) (px - (y - py), py + (x - px))]);
  }

  void drop() {
    if (full) return;
    while (_tryMove(0, 1)) {}
    _lock();
  }

  void tick() {
    if (!full && !_tryMove(0, 1)) _lock();
  }

  void startOver() {
    for (final row in grid) {
      row.fillRange(0, columns, null);
    }
    full = false;
    _spawn();
  }

  bool _tryMove(int dx, int dy) =>
      _tryPlace([for (final (x, y) in piece) (x + dx, y + dy)]);

  bool _tryPlace(List<Cell> cells) {
    if (full || !cells.every(_isFree)) return false;
    piece = cells;
    return true;
  }

  bool _isFree(Cell cell) {
    final (x, y) = cell;
    return x >= 0 && x < columns && y >= 0 && y < rows && grid[y][x] == null;
  }

  void _lock() {
    for (final (x, y) in piece) {
      grid[y][x] = shape;
    }
    grid.removeWhere((row) => !row.contains(null));
    final cleared = rows - grid.length;
    lines += cleared;
    grid.insertAll(
      0,
      List.generate(cleared, (_) => List<int?>.filled(columns, null)),
    );
    _spawn();
  }

  void _spawn() {
    shape = _random.nextInt(_shapesPerLevel[level - 1]);
    piece = [for (final (x, y) in _shapes[shape]) (x + 3, y)];
    full = !piece.every(_isFree);
  }
}
