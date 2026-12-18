import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'levels/level_def.dart';

/// Which levels are unlocked and the best result on each, saved on device.
class Progress extends ChangeNotifier {
  Progress._(this._prefs);

  static Future<Progress> load() async => Progress._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _unlockedKey = 'unlocked';
  static String _starsKey(int level) => 'stars_$level';
  static String _scoreKey(int level) => 'score_$level';

  /// Highest level number the player may start.
  int get unlocked => (_prefs.getInt(_unlockedKey) ?? 1).clamp(1, levels.length);

  bool isUnlocked(int level) => level <= unlocked;
  int stars(int level) => _prefs.getInt(_starsKey(level)) ?? 0;
  int bestScore(int level) => _prefs.getInt(_scoreKey(level)) ?? 0;

  int get totalStars => [for (final l in levels) stars(l.number)].fold(0, (a, b) => a + b);

  /// Records a cleared level, keeping the best stars and score, and unlocks the next.
  Future<void> recordWin(int level, {required int stars, required int score}) async {
    if (stars > this.stars(level)) await _prefs.setInt(_starsKey(level), stars);
    if (score > bestScore(level)) await _prefs.setInt(_scoreKey(level), score);
    if (level + 1 > unlocked && level < levels.length) await _prefs.setInt(_unlockedKey, level + 1);
    notifyListeners();
  }

  Future<void> reset() async {
    await _prefs.clear();
    notifyListeners();
  }
}
