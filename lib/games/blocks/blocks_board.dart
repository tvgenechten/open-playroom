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
/// A falling piece can be moved and turned. Full rows disappear, and every
/// [rowsPerLevel] rows the level goes up: the pieces fall a bit faster and new shapes appear.
/// A full board is not a loss: [startOver] empties it and keeps the level.
class BlocksBoard {
  BlocksBoard([Random? random]) : _random = random ?? Random() {
    nextShape = _randomShape();
    _spawn();
  }

  static const columns = 8;
  static const rows = 12;
  static const maxLevel = 5;
  static const rowsPerLevel = 5;

  static List<Cell> cellsOf(int shape) => _shapes[shape];

  final Random _random;

  /// The colour (shape number) of every settled square, or null where it is empty.
  final grid = List.generate(rows, (_) => List<int?>.filled(columns, null));

  /// Full rows on their way out; the game waits until [finishClearing] is called.
  final clearing = <int>[];
  var lines = 0;
  var full = false;
  late int shape;
  late int nextShape;
  late List<Cell> piece;

  int get level => min(maxLevel, 1 + lines ~/ rowsPerLevel);

  int get rowsToNextLevel =>
      level == maxLevel ? 0 : rowsPerLevel - lines % rowsPerLevel;

  Duration get tickInterval => Duration(milliseconds: 1500 - 200 * (level - 1));

  /// Where the piece would land if it fell straight down.
  List<Cell> get ghost {
    var cells = piece;
    while (true) {
      final lower = [for (final (x, y) in cells) (x, y + 1)];
      if (!lower.every(_isFree)) return cells;
      cells = lower;
    }
  }

  int? colorAt(int x, int y) => piece.contains((x, y)) ? shape : grid[y][x];

  void left() => _tryMove(-1, 0);

  void right() => _tryMove(1, 0);

  void rotate() {
    if (shape == 0) return; // a square looks the same turned
    final (px, py) = piece[1];
    _tryPlace([for (final (x, y) in piece) (px - (y - py), py + (x - px))]);
  }

  /// Moves the piece one row down; returns true when it landed instead.
  bool tick() {
    if (full || clearing.isNotEmpty || _tryMove(0, 1)) return false;
    _land();
    return true;
  }

  void finishClearing() {
    for (final y in clearing.reversed) {
      grid.removeAt(y);
    }
    grid.insertAll(
      0,
      List.generate(clearing.length, (_) => List<int?>.filled(columns, null)),
    );
    lines += clearing.length;
    clearing.clear();
    _spawn();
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
    if (full || clearing.isNotEmpty || !cells.every(_isFree)) return false;
    piece = cells;
    return true;
  }

  bool _isFree(Cell cell) {
    final (x, y) = cell;
    return x >= 0 && x < columns && y >= 0 && y < rows && grid[y][x] == null;
  }

  void _land() {
    for (final (x, y) in piece) {
      grid[y][x] = shape;
    }
    clearing.addAll([
      for (var y = 0; y < rows; y++)
        if (!grid[y].contains(null)) y,
    ]);
    if (clearing.isEmpty) _spawn();
  }

  int _randomShape() => _random.nextInt(_shapesPerLevel[level - 1]);

  void _spawn() {
    shape = nextShape;
    nextShape = _randomShape();
    piece = [for (final (x, y) in _shapes[shape]) (x + 3, y)];
    full = !piece.every(_isFree);
  }
}
