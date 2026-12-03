import 'package:flutter_bloc/flutter_bloc.dart';

import '../engine/game_engine.dart';
import '../services/haptics_service.dart';
import '../services/score_storage.dart';
import 'game_state.dart';

/// Connects the pure [GameEngine] to the UI.
///
/// The UI calls [swipe] and [restart]; the cubit asks the engine for the new
/// board, updates score/best score, triggers haptics and emits a new state.
class GameCubit extends Cubit<GameState> {
  GameCubit({
    required GameEngine engine,
    required ScoreStorage storage,
    required HapticsService haptics,
  }) : _engine = engine,
       _storage = storage,
       _haptics = haptics,
       super(GameState(tiles: engine.newGame(), bestScore: storage.bestScore));

  final GameEngine _engine;
  final ScoreStorage _storage;
  final HapticsService _haptics;

  void swipe(Direction direction) {
    if (state.isGameOver) return;

    final result = _engine.move(state.tiles, direction);
    if (!result.moved) return; // Invalid swipe: no new tile, no state change.

    final tiles = _engine.spawnTile(result.tiles);
    final score = state.score + result.scoreGained;
    final isGameOver = _engine.isGameOver(tiles);

    if (score > state.bestScore) _storage.saveBestScore(score);

    emit(
      GameState(
        tiles: tiles,
        mergedAway: result.mergedAway,
        score: score,
        bestScore: score > state.bestScore ? score : state.bestScore,
        isGameOver: isGameOver,
      ),
    );

    if (isGameOver) {
      _haptics.gameOver();
    } else if (result.merged) {
      _haptics.merge();
    }
  }

  void restart() {
    emit(GameState(tiles: _engine.newGame(), bestScore: state.bestScore));
  }
}
