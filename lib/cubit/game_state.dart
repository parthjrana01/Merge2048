import '../engine/tile.dart';

/// Immutable snapshot of everything the UI needs to draw the game.
class GameState {
  const GameState({
    required this.tiles,
    this.mergedAway = const [],
    this.score = 0,
    this.bestScore = 0,
    this.isGameOver = false,
  });

  /// Tiles currently on the board.
  final List<Tile> tiles;

  /// Tiles absorbed by the last move. Drawn underneath [tiles] so they
  /// visibly slide into the tile they merged with.
  final List<Tile> mergedAway;

  final int score;
  final int bestScore;
  final bool isGameOver;
}
