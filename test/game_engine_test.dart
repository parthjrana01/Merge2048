import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:merge2048/engine/game_engine.dart';

void main() {
  late GameEngine engine;

  setUp(() => engine = GameEngine(random: Random(42)));

  /// Applies [direction] to [grid] and returns the resulting value grid.
  List<List<int>> slide(List<List<int>> grid, Direction direction) {
    final result = engine.move(engine.fromValueGrid(grid), direction);
    return GameEngine.toValueGrid(result.tiles);
  }

  group('slide', () {
    final board = [
      [0, 2, 0, 4],
      [0, 0, 0, 0],
      [8, 0, 0, 0],
      [0, 0, 16, 0],
    ];

    test('left', () {
      expect(slide(board, Direction.left), [
        [2, 4, 0, 0],
        [0, 0, 0, 0],
        [8, 0, 0, 0],
        [16, 0, 0, 0],
      ]);
    });

    test('right', () {
      expect(slide(board, Direction.right), [
        [0, 0, 2, 4],
        [0, 0, 0, 0],
        [0, 0, 0, 8],
        [0, 0, 0, 16],
      ]);
    });

    test('up', () {
      expect(slide(board, Direction.up), [
        [8, 2, 16, 4],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ]);
    });

    test('down', () {
      expect(slide(board, Direction.down), [
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [8, 2, 16, 4],
      ]);
    });
  });

  group('merge', () {
    List<List<int>> row(List<int> r) => [
      r,
      [0, 0, 0, 0],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
    ];

    test('[2,2,2,2] -> [4,4,0,0]', () {
      expect(slide(row([2, 2, 2, 2]), Direction.left).first, [4, 4, 0, 0]);
    });

    test('[2,2,2,2] right -> [0,0,4,4]', () {
      expect(slide(row([2, 2, 2, 2]), Direction.right).first, [0, 0, 4, 4]);
    });

    test('no double merge: [2,2,4,0] -> [4,4,0,0], not [8,...]', () {
      expect(slide(row([2, 2, 4, 0]), Direction.left).first, [4, 4, 0, 0]);
    });

    test('no double merge: [4,4,8,8] -> [8,16,0,0]', () {
      expect(slide(row([4, 4, 8, 8]), Direction.left).first, [8, 16, 0, 0]);
    });

    test('merges across gaps: [2,0,0,2] -> [4,0,0,0]', () {
      expect(slide(row([2, 0, 0, 2]), Direction.left).first, [4, 0, 0, 0]);
    });

    test('three equal tiles merge the pair nearest the wall', () {
      expect(slide(row([2, 2, 2, 0]), Direction.right).first, [0, 0, 2, 4]);
    });

    test('vertical merge', () {
      final grid = slide([
        [2, 0, 0, 0],
        [2, 0, 0, 0],
        [4, 0, 0, 0],
        [4, 0, 0, 0],
      ], Direction.up);
      expect([for (final r in grid) r[0]], [4, 8, 0, 0]);
    });

    test('absorbed tiles are reported at the merge target', () {
      final result = engine.move(
        engine.fromValueGrid(row([2, 0, 0, 2])),
        Direction.left,
      );
      expect(result.mergedAway, hasLength(1));
      expect(
        (result.mergedAway.single.row, result.mergedAway.single.col),
        (0, 0),
      );
      expect(result.tiles.single.isMerged, isTrue);
    });
  });

  group('score', () {
    test('adds the value of each merged tile', () {
      final result = engine.move(
        engine.fromValueGrid([
          [2, 2, 4, 4],
          [8, 8, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ]),
        Direction.left,
      );
      expect(result.scoreGained, 4 + 8 + 16);
    });

    test('is zero when nothing merges', () {
      final result = engine.move(
        engine.fromValueGrid([
          [0, 2, 0, 4],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ]),
        Direction.left,
      );
      expect(result.scoreGained, 0);
      expect(result.moved, isTrue);
    });
  });

  group('moved flag', () {
    test('is false when the swipe changes nothing', () {
      final result = engine.move(
        engine.fromValueGrid([
          [2, 4, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ]),
        Direction.left,
      );
      expect(result.moved, isFalse);
    });
  });

  group('spawn', () {
    test('newGame starts with two tiles of value 2 or 4', () {
      final tiles = engine.newGame();
      expect(tiles, hasLength(2));
      expect(tiles.every((t) => t.value == 2 || t.value == 4), isTrue);
      expect(tiles.every((t) => t.isNew), isTrue);
    });

    test('spawns only on empty cells', () {
      final tiles = engine.fromValueGrid([
        [2, 4, 2, 4],
        [4, 2, 4, 2],
        [2, 4, 2, 4],
        [4, 2, 4, 0],
      ]);
      final spawned = engine.spawnTile(tiles).last;
      expect((spawned.row, spawned.col), (3, 3));
    });
  });

  group('game over', () {
    test('full board with no merges is game over', () {
      expect(
        engine.isGameOver(
          engine.fromValueGrid([
            [2, 4, 2, 4],
            [4, 2, 4, 2],
            [2, 4, 2, 4],
            [4, 2, 4, 2],
          ]),
        ),
        isTrue,
      );
    });

    test('full board with a possible merge is not game over', () {
      expect(
        engine.isGameOver(
          engine.fromValueGrid([
            [2, 4, 2, 4],
            [4, 2, 4, 2],
            [2, 4, 2, 4],
            [4, 2, 4, 4],
          ]),
        ),
        isFalse,
      );
    });

    test('board with an empty cell is not game over', () {
      expect(
        engine.isGameOver(
          engine.fromValueGrid([
            [2, 4, 2, 4],
            [4, 2, 4, 2],
            [2, 4, 2, 4],
            [4, 2, 4, 0],
          ]),
        ),
        isFalse,
      );
    });
  });
}
