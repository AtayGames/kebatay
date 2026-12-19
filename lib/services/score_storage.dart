import 'package:shared_preferences/shared_preferences.dart';

class ScoreStorage {
  static const _bestKey = 'best_score';

  Future<int> loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_bestKey) ?? 0;
  }

  Future<void> saveBest(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_bestKey) ?? 0;
    if (score > current) {
      await prefs.setInt(_bestKey, score);
    }
  }
}
