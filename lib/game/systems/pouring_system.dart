import '../configuration/game_config.dart';
import '../models/game_state.dart';
import '../models/glass_state.dart';
import 'scoring_system.dart';

class PouringSystem {
  final ScoringSystem scoring;
  PouringSystem(this.scoring);

  /// Pours into the target glass for [dt] seconds. Returns points delta.
  int pour(GameStateModel state, GlassState glass, double dt) {
    if (state.phase != PlayPhase.playing) return 0;
    if (glass.isDone) return 0;
    glass.status = GlassStatus.filling;
    glass.fill += GameConfig.pourRatePerSecond * dt;
    if (glass.fill >= GameConfig.maxFill) {
      glass.fill = GameConfig.maxFill;
      final delta = scoring.evaluateGlass(glass);
      state.score += delta;
      return delta;
    }
    return 0;
  }

  /// Called when player releases pour to score partial fills.
  int finalizePour(GameStateModel state, GlassState glass) {
    if (state.phase != PlayPhase.playing) return 0;
    if (glass.isDone) return 0;
    if (glass.fill <= 0.01) {
      glass.status = GlassStatus.empty;
      return 0;
    }
    final delta = scoring.evaluateGlass(glass);
    state.score += delta;
    // If it was incomplete (below good), leave it fillable but keep points 0.
    if (glass.status == GlassStatus.filling) {
      // remain in filling/partial state; no score awarded yet.
    }
    return delta;
  }
}
