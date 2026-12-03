import 'dart:math';

import 'tile.dart';

enum Direction { left, right, up, down }

/// Result of applying one swipe to the board.
class MoveResult {
  const MoveResult({
    required this.tiles,
    required this.mergedAway,
    required this.scoreGained,
    required this.moved,
  });

  /// Tiles still on the board after the move (before a new tile spawns).
  final List<Tile> tiles;

  /// Tiles that were absorbed by a merge. They keep their id and are moved
  /// to the merge target, so the UI can slide them in before hiding them.
  final List<Tile> mergedAway;

  /// Sum of all newly merged tile values (classic 2048 scoring).
  final int scoreGained;

  /// False if the swipe changed nothing (then no tile should spawn).
  final bool moved;

  bool get merged => mergedAway.isNotEmpty;
}

/// Pure Dart 2048 rules: sliding, merging, spawning and game-over detection.
///
/// It has no Flutter imports, so it can be unit tested with plain `dart test`.
/// The board is represented as a list of [Tile]s; empty cells are simply
/// positions with no tile.
class GameEngine {
  GameEngine({Random? random}) : _random = random ?? Random();

  static const int size = 4;

  final Random _random;
  int _nextId = 0;

  /// Starts a game with two random tiles.
  List<Tile> newGame() => spawnTile(spawnTile(const []));

  /// Slides every row/column toward [direction] and merges equal neighbours.
  MoveResult move(List<Tile> tiles, Direction direction) {
    final grid = _toTileGrid(tiles);
    final result = <Tile>[];
    final mergedAway = <Tile>[];
    var score = 0;
    var moved = false;

    for (var line = 0; line < size; line++) {
      // Collect this line's tiles in travel order: the tile closest to the
      // wall we slide toward comes first.
      final lineTiles = <Tile>[
        // `?` skips empty (null) cells.
        for (var i = 0; i < size; i++) ?_at(grid, line, i, direction),
      ];

      final placed = <Tile>[];
      var lastWasMerged = false;
      for (final tile in lineTiles) {
        final last = placed.isEmpty ? null : placed.last;
        // Merge only with a tile that hasn't merged this turn,
        // so [2,2,4] becomes [4,4] and not [8].
        if (last != null && last.value == tile.value && !lastWasMerged) {
          final merged = last.copyWith(value: last.value * 2, isMerged: true);
          placed[placed.length - 1] = merged;
          mergedAway.add(tile.copyWith(row: merged.row, col: merged.col));
          score += merged.value;
          lastWasMerged = true;
          moved = true;
        } else {
          final (row, col) = _coords(line, placed.length, direction);
          if (row != tile.row || col != tile.col) moved = true;
          placed.add(
            tile.copyWith(row: row, col: col, isNew: false, isMerged: false),
          );
          lastWasMerged = false;
        }
      }
      result.addAll(placed);
    }

    return MoveResult(
      tiles: moved ? result : tiles,
      mergedAway: mergedAway,
      scoreGained: score,
      moved: moved,
    );
  }

  /// Adds a tile (90% a 2, 10% a 4) on a random empty cell.
  List<Tile> spawnTile(List<Tile> tiles) {
    final occupied = {for (final t in tiles) (t.row, t.col)};
    final empty = [
      for (var r = 0; r < size; r++)
        for (var c = 0; c < size; c++)
          if (!occupied.contains((r, c))) (r, c),
    ];
    if (empty.isEmpty) return tiles;

    final (row, col) = empty[_random.nextInt(empty.length)];
    final value = _random.nextDouble() < 0.9 ? 2 : 4;
    return [
      ...tiles,
      Tile(id: _nextId++, value: value, row: row, col: col, isNew: true),
    ];
  }

  /// The game is over when the board is full and no neighbours can merge.
  bool isGameOver(List<Tile> tiles) {
    if (tiles.length < size * size) return false;
    final grid = toValueGrid(tiles);
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        final v = grid[r][c];
        if (c + 1 < size && grid[r][c + 1] == v) return false;
        if (r + 1 < size && grid[r + 1][c] == v) return false;
      }
    }
    return true;
  }

  /// Builds tiles from a grid of values (0 = empty). Handy for tests.
  List<Tile> fromValueGrid(List<List<int>> grid) => [
    for (var r = 0; r < size; r++)
      for (var c = 0; c < size; c++)
        if (grid[r][c] != 0)
          Tile(id: _nextId++, value: grid[r][c], row: r, col: c),
  ];

  /// Converts tiles to a grid of values (0 = empty).
  static List<List<int>> toValueGrid(List<Tile> tiles) {
    final grid = List.generate(size, (_) => List.filled(size, 0));
    for (final t in tiles) {
      grid[t.row][t.col] = t.value;
    }
    return grid;
  }

  static List<List<Tile?>> _toTileGrid(List<Tile> tiles) {
    final grid = List.generate(size, (_) => List<Tile?>.filled(size, null));
    for (final t in tiles) {
      grid[t.row][t.col] = t;
    }
    return grid;
  }

  /// Maps (line, index-along-travel) to a board (row, col) for a direction.
  /// Index 0 is always the cell against the wall we slide toward.
  static (int, int) _coords(int line, int i, Direction d) => switch (d) {
    Direction.left => (line, i),
    Direction.right => (line, size - 1 - i),
    Direction.up => (i, line),
    Direction.down => (size - 1 - i, line),
  };

  static Tile? _at(List<List<Tile?>> grid, int line, int i, Direction d) {
    final (r, c) = _coords(line, i, d);
    return grid[r][c];
  }
}
