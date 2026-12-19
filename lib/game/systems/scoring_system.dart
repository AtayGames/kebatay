import '../configuration/game_config.dart';
import '../models/glass_state.dart';
import '../models/game_state.dart';

class ScoringSystem {
  static const int perfectScore = 100;
  static const int greatScore = 70;
  static const int goodScore = 40;
  static const int overflowPenalty = 25;

  /// Returns points delta and updates glass state.
  int evaluateGlass(GlassState glass) {
    if (glass.isDone) return 0;
    final f = glass.fill;
    if (f > 1.0) {
      glass.status = GlassStatus.overflow;
      glass.scoreAwarded = -overflowPenalty;
      return -overflowPenalty;
    }
    if (f >= GameConfig.idealMin && f <= GameConfig.idealMax) {
      glass.status = GlassStatus.completed;
      glass.scoreAwarded = perfectScore;
      return perfectScore;
    }
    if (f >= GameConfig.greatMin) {
      glass.status = GlassStatus.completed;
      glass.scoreAwarded = greatScore;
      return greatScore;
    }
    if (f >= GameConfig.goodMin) {
      glass.status = GlassStatus.completed;
      glass.scoreAwarded = goodScore;
      return goodScore;
    }
    // below good: keep filling (incomplete)
    glass.status = GlassStatus.filling;
    return 0;
  }

  String ratingFor(GameStateModel state) {
    final p = state.perfectCount;
    final o = state.overflowCount;
    if (p >= 4 && o == 0) return 'Tea Master';
    if (p >= 2 && o <= 1) return 'Skilled Pourer';
    if (state.completedCount >= 2) return 'Apprentice';
    return 'Keep Practicing';
  }
}
