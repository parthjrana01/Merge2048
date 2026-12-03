import 'package:shared_preferences/shared_preferences.dart';

/// Persists the best score locally with shared_preferences.
class ScoreStorage {
  ScoreStorage(this._prefs);

  static const _bestScoreKey = 'best_score';

  final SharedPreferences _prefs;

  int get bestScore => _prefs.getInt(_bestScoreKey) ?? 0;

  Future<void> saveBestScore(int score) => _prefs.setInt(_bestScoreKey, score);
}
