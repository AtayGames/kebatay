import 'glass_state.dart';

enum PlayPhase { ready, playing, paused, gameOver }

class GameStateModel {
  PlayPhase phase = PlayPhase.ready;
  double timeLeft = 60;
  int score = 0;
  int bestScore = 0;
  bool soundEnabled = true;
  bool musicEnabled = true;
  final List<GlassState> glasses;

  GameStateModel({required int glassCount})
    : glasses = List.generate(glassCount, (i) => GlassState(index: i));

  int get completedCount =>
      glasses.where((g) => g.status == GlassStatus.completed).length;
  int get overflowCount =>
      glasses.where((g) => g.status == GlassStatus.overflow).length;
  int get perfectCount => glasses.where((g) => g.scoreAwarded >= 100).length;

  void reset(double roundSeconds) {
    phase = PlayPhase.ready;
    timeLeft = roundSeconds;
    score = 0;
    for (final g in glasses) {
      g.reset();
    }
  }
}
