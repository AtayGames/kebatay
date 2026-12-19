import '../models/game_state.dart';

class GameTimerSystem {
  void update(GameStateModel state, double dt) {
    if (state.phase != PlayPhase.playing) return;
    state.timeLeft -= dt;
    if (state.timeLeft <= 0) {
      state.timeLeft = 0;
      state.phase = PlayPhase.gameOver;
    }
  }
}
